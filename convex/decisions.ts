import { query, mutation, internalQuery, internalMutation } from "./_generated/server";
import { v } from "convex/values";
import { internal } from "./_generated/api";

const optionValidator = v.object({
  id: v.string(),
  name: v.string(),
  notes: v.optional(v.string()),
});

const criterionValidator = v.object({
  id: v.string(),
  name: v.string(),
  weight: v.float64(),
  isAISuggested: v.boolean(),
});

const scoreValidator = v.object({
  optionId: v.string(),
  criterionId: v.string(),
  value: v.float64(),
});

const resultsValidator = v.object({
  rankedOptions: v.array(
    v.object({
      optionId: v.string(),
      totalScore: v.float64(),
      rank: v.float64(),
    })
  ),
  winnerId: v.string(),
  aiExplanation: v.optional(v.string()),
  aiConfidence: v.optional(v.float64()),
});

// ─── Create a completed decision ───
export const create = mutation({
  args: {
    title: v.string(),
    category: v.optional(v.string()),
    options: v.array(optionValidator),
    criteria: v.array(criterionValidator),
    scores: v.array(scoreValidator),
    results: resultsValidator,
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Not authenticated");

    const decisionId = await ctx.db.insert("decisions", {
      userId: identity.subject as any,
      title: args.title,
      category: args.category,
      status: "completed",
      options: args.options,
      criteria: args.criteria,
      scores: args.scores,
      results: args.results,
      createdAt: Date.now(),
      completedAt: Date.now(),
    });

    // Schedule AI embedding generation and insight regeneration
    await ctx.scheduler.runAfter(0, internal.ai.generateEmbedding, {
      decisionId,
    });
    await ctx.scheduler.runAfter(0, internal.insights.regenerateInsights, {
      userId: identity.subject as any,
    });

    return decisionId;
  },
});

// ─── Save a draft ───
export const saveDraft = mutation({
  args: {
    decisionId: v.optional(v.id("decisions")),
    title: v.string(),
    category: v.optional(v.string()),
    options: v.array(optionValidator),
    criteria: v.array(criterionValidator),
    scores: v.array(scoreValidator),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Not authenticated");

    if (args.decisionId) {
      await ctx.db.patch(args.decisionId, {
        title: args.title,
        category: args.category,
        options: args.options,
        criteria: args.criteria,
        scores: args.scores,
        status: "draft",
      });
      return args.decisionId;
    }

    return await ctx.db.insert("decisions", {
      userId: identity.subject as any,
      title: args.title,
      category: args.category,
      status: "draft",
      options: args.options,
      criteria: args.criteria,
      scores: args.scores,
      createdAt: Date.now(),
    });
  },
});

// ─── Get recent decisions (Home screen) ───
export const getRecent = query({
  args: { limit: v.optional(v.float64()) },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    return await ctx.db
      .query("decisions")
      .withIndex("by_userId_createdAt", (q) =>
        q.eq("userId", identity.subject as any)
      )
      .order("desc")
      .take(args.limit ?? 10);
  },
});

// ─── Get all decisions (History) ───
export const getAll = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return [];

    return await ctx.db
      .query("decisions")
      .withIndex("by_userId", (q) =>
        q.eq("userId", identity.subject as any)
      )
      .order("desc")
      .collect();
  },
});

// ─── Get single decision ───
export const getById = query({
  args: { decisionId: v.id("decisions") },
  handler: async (ctx, args) => {
    return await ctx.db.get(args.decisionId);
  },
});

// ─── Archive a decision ───
export const archive = mutation({
  args: { decisionId: v.id("decisions") },
  handler: async (ctx, args) => {
    await ctx.db.patch(args.decisionId, { status: "archived" });
  },
});

// ─── Delete a decision ───
export const remove = mutation({
  args: { decisionId: v.id("decisions") },
  handler: async (ctx, args) => {
    await ctx.db.delete(args.decisionId);
  },
});

// ─── Internal queries (used by AI actions) ───
export const getByIdInternal = internalQuery({
  args: { decisionId: v.id("decisions") },
  handler: async (ctx, args) => {
    return await ctx.db.get(args.decisionId);
  },
});

export const getAllForUser = internalQuery({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    return await ctx.db
      .query("decisions")
      .withIndex("by_userId_status", (q) =>
        q.eq("userId", args.userId).eq("status", "completed")
      )
      .collect();
  },
});

export const getByIds = internalQuery({
  args: { ids: v.array(v.id("decisions")) },
  handler: async (ctx, args) => {
    const results = [];
    for (const id of args.ids) {
      const doc = await ctx.db.get(id);
      if (doc) results.push(doc);
    }
    return results;
  },
});

export const setEmbedding = internalMutation({
  args: {
    decisionId: v.id("decisions"),
    embedding: v.array(v.float64()),
  },
  handler: async (ctx, args) => {
    await ctx.db.patch(args.decisionId, { embedding: args.embedding });
  },
});

export const setAIExplanation = internalMutation({
  args: {
    decisionId: v.id("decisions"),
    explanation: v.string(),
  },
  handler: async (ctx, args) => {
    const decision = await ctx.db.get(args.decisionId);
    if (!decision || !decision.results) return;

    await ctx.db.patch(args.decisionId, {
      results: {
        ...decision.results,
        aiExplanation: args.explanation,
      },
    });
  },
});
