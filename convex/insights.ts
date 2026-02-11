"use node";

import {
  action,
  internalAction,
  query,
  internalQuery,
  internalMutation,
} from "./_generated/server";
import { internal } from "./_generated/api";
import { v } from "convex/values";
import OpenAI from "openai";

const openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });

// ─── Find similar past decisions via vector search ───
export const findSimilar = action({
  args: {
    title: v.string(),
    options: v.array(v.string()),
    category: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    const text = `Decision: ${args.title}. Options: ${args.options.join(", ")}`;
    const embeddingResponse = await openai.embeddings.create({
      model: "text-embedding-3-small",
      input: text,
    });

    const queryEmbedding = embeddingResponse.data[0].embedding;

    const results = await ctx.vectorSearch("decisions", "by_embedding", {
      vector: queryEmbedding,
      limit: 5,
      filter: (q) => q.eq("userId", identity.subject as any),
    });

    const decisions = await ctx.runQuery(internal.decisions.getByIds, {
      ids: results.map((r) => r._id),
    });

    return decisions.map((d, i) => ({
      ...d,
      similarityScore: results[i]._score,
    }));
  },
});

// ─── Regenerate user insights (called after each decision) ───
export const regenerateInsights = internalAction({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    const decisions = await ctx.runQuery(internal.decisions.getAllForUser, {
      userId: args.userId,
    });

    if (decisions.length < 3) return;

    const summary = decisions.map((d) => ({
      title: d.title,
      category: d.category,
      criteria: d.criteria.map((c) => ({ name: c.name, weight: c.weight })),
      winner: d.options.find((o) => o.id === d.results?.winnerId)?.name,
    }));

    const response = await openai.chat.completions.create({
      model: "gpt-4o-mini",
      messages: [
        {
          role: "system",
          content: `Analyze the user's decision history and generate 2-3 insights about their decision-making patterns. Return JSON: { "insights": [{ "type": "preference_pattern" | "criteria_tendency" | "category_trend", "content": "human-readable insight string" }] }. Examples: "You tend to prioritize Fun over Cost", "Your career decisions lean heavily toward growth opportunities".`,
        },
        { role: "user", content: JSON.stringify(summary) },
      ],
      response_format: { type: "json_object" },
    });

    const parsed = JSON.parse(response.choices[0].message.content ?? "{}");

    // Clear old insights
    const oldInsights = await ctx.runQuery(internal.insights.getForUserInternal, {
      userId: args.userId,
    });
    for (const old of oldInsights) {
      await ctx.runMutation(internal.insights.remove, { id: old._id });
    }

    // Insert new insights
    for (const insight of parsed.insights ?? []) {
      await ctx.runMutation(internal.insights.insert, {
        userId: args.userId,
        insightType: insight.type,
        content: insight.content,
        generatedAt: Date.now(),
      });
    }
  },
});

// ─── Public query: get insights for current user ───
export const getForUser = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    return await ctx.db
      .query("aiInsights")
      .withIndex("by_userId", (q) =>
        q.eq("userId", identity.subject as any)
      )
      .collect();
  },
});

// ─── Internal helpers ───
export const getForUserInternal = internalQuery({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    return await ctx.db
      .query("aiInsights")
      .withIndex("by_userId", (q) => q.eq("userId", args.userId))
      .collect();
  },
});

export const remove = internalMutation({
  args: { id: v.id("aiInsights") },
  handler: async (ctx, args) => {
    await ctx.db.delete(args.id);
  },
});

export const insert = internalMutation({
  args: {
    userId: v.id("users"),
    insightType: v.string(),
    content: v.string(),
    generatedAt: v.number(),
  },
  handler: async (ctx, args) => {
    await ctx.db.insert("aiInsights", {
      userId: args.userId,
      insightType: args.insightType,
      content: args.content,
      generatedAt: args.generatedAt,
    });
  },
});
