"use node";

import { action, internalAction } from "./_generated/server";
import { internal } from "./_generated/api";
import { v } from "convex/values";
import OpenAI from "openai";

const openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });

// ─── Suggest criteria based on decision context ───
export const suggestCriteria = action({
  args: {
    title: v.string(),
    options: v.array(v.string()),
    existingCriteria: v.optional(v.array(v.string())),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();

    let userContext = "";
    if (identity) {
      const profile = await ctx.runQuery(internal.users.getProfileInternal, {
        userId: identity.subject as any,
      });
      if (profile?.defaultCriteria?.length) {
        userContext = `User's preferred criteria: ${profile.defaultCriteria.join(", ")}. `;
      }
    }

    const response = await openai.chat.completions.create({
      model: "gpt-4o-mini",
      messages: [
        {
          role: "system",
          content:
            "You are a decision-making assistant. Suggest 3-5 relevant criteria for evaluating the given options. Return ONLY a JSON object with a 'criteria' key containing an array of criterion name strings. Be specific and relevant to the context.",
        },
        {
          role: "user",
          content: `${userContext}Decision: "${args.title}". Options: ${args.options.join(", ")}. ${
            args.existingCriteria?.length
              ? `Already selected: ${args.existingCriteria.join(", ")}`
              : ""
          }`,
        },
      ],
      response_format: { type: "json_object" },
    });

    const parsed = JSON.parse(response.choices[0].message.content ?? "{}");
    return (parsed.criteria as string[]) ?? [];
  },
});

// ─── Generate embedding for a decision (called internally after creation) ───
export const generateEmbedding = internalAction({
  args: { decisionId: v.id("decisions") },
  handler: async (ctx, args) => {
    const decision = await ctx.runQuery(internal.decisions.getByIdInternal, {
      decisionId: args.decisionId,
    });
    if (!decision) return;

    const winnerName =
      decision.options.find((o) => o.id === decision.results?.winnerId)?.name ??
      "none";

    const text = [
      `Decision: ${decision.title}`,
      `Category: ${decision.category ?? "general"}`,
      `Options: ${decision.options.map((o) => o.name).join(", ")}`,
      `Criteria: ${decision.criteria.map((c) => `${c.name} (weight: ${c.weight})`).join(", ")}`,
      `Winner: ${winnerName}`,
    ].join(". ");

    const response = await openai.embeddings.create({
      model: "text-embedding-3-small",
      input: text,
    });

    await ctx.runMutation(internal.decisions.setEmbedding, {
      decisionId: args.decisionId,
      embedding: response.data[0].embedding,
    });
  },
});

// ─── Generate AI explanation for results ───
export const explainResults = action({
  args: { decisionId: v.id("decisions") },
  handler: async (ctx, args) => {
    const decision = await ctx.runQuery(internal.decisions.getByIdInternal, {
      decisionId: args.decisionId,
    });
    if (!decision || !decision.results) throw new Error("Decision not found");

    const optionScores = decision.results.rankedOptions.map((r) => {
      const option = decision.options.find((o) => o.id === r.optionId);
      return `${option?.name}: ${r.totalScore.toFixed(2)} (rank #${r.rank})`;
    });

    const criteriaWeights = decision.criteria
      .map((c) => `${c.name}: weight ${c.weight}`)
      .join(", ");

    const prompt = `Decision: "${decision.title}"
Options ranked: ${optionScores.join("; ")}
Criteria weights: ${criteriaWeights}
Scores: ${JSON.stringify(decision.scores)}

Explain why the winner was chosen, highlight key trade-offs, and note any close calls.`;

    const response = await openai.chat.completions.create({
      model: "gpt-4o-mini",
      messages: [
        {
          role: "system",
          content:
            "You are a decision analysis expert. Provide a concise explanation (3-4 sentences) of why the winning option scored highest. Highlight trade-offs and close calls. Be conversational and helpful.",
        },
        { role: "user", content: prompt },
      ],
    });

    const explanation = response.choices[0].message.content ?? "";

    await ctx.runMutation(internal.decisions.setAIExplanation, {
      decisionId: args.decisionId,
      explanation,
    });

    return explanation;
  },
});

// ─── Suggest weights based on user history ───
export const suggestWeights = action({
  args: {
    criteriaNames: v.array(v.string()),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return null;

    const pastDecisions = await ctx.runQuery(
      internal.decisions.getAllForUser,
      { userId: identity.subject as any }
    );

    if (pastDecisions.length < 3) return null;

    const historicalWeights = pastDecisions.flatMap((d) =>
      d.criteria.map((c) => ({ name: c.name, weight: c.weight }))
    );

    const response = await openai.chat.completions.create({
      model: "gpt-4o-mini",
      messages: [
        {
          role: "system",
          content:
            'Based on the user\'s historical weight patterns, suggest weights (1-5) for the given criteria. Return JSON: { "weights": { "criterionName": number } }',
        },
        {
          role: "user",
          content: `Historical weights: ${JSON.stringify(historicalWeights)}. Suggest weights for: ${args.criteriaNames.join(", ")}`,
        },
      ],
      response_format: { type: "json_object" },
    });

    const parsed = JSON.parse(response.choices[0].message.content ?? "{}");
    return parsed.weights ?? null;
  },
});
