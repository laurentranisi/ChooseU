import { defineSchema, defineTable } from "convex/server";
import { v } from "convex/values";
import { authTables } from "@convex-dev/auth/server";

export default defineSchema({
  ...authTables,

  // ─── User Profiles ───
  userProfiles: defineTable({
    userId: v.id("users"),
    displayName: v.optional(v.string()),
    isGuest: v.boolean(),
    defaultCriteria: v.optional(v.array(v.string())),
    aiPersonalization: v.optional(
      v.object({
        enabled: v.boolean(),
        learningLevel: v.string(), // "minimal" | "moderate" | "full"
      })
    ),
    createdAt: v.number(),
  }).index("by_userId", ["userId"]),

  // ─── Decisions ───
  decisions: defineTable({
    userId: v.id("users"),
    title: v.string(),
    category: v.optional(v.string()),
    status: v.string(), // "draft" | "completed" | "archived"
    options: v.array(
      v.object({
        id: v.string(),
        name: v.string(),
        notes: v.optional(v.string()),
      })
    ),
    criteria: v.array(
      v.object({
        id: v.string(),
        name: v.string(),
        weight: v.float64(),
        isAISuggested: v.boolean(),
      })
    ),
    scores: v.array(
      v.object({
        optionId: v.string(),
        criterionId: v.string(),
        value: v.float64(),
      })
    ),
    results: v.optional(
      v.object({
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
      })
    ),
    embedding: v.optional(v.array(v.float64())),
    createdAt: v.number(),
    completedAt: v.optional(v.number()),
  })
    .index("by_userId", ["userId"])
    .index("by_userId_status", ["userId", "status"])
    .index("by_userId_createdAt", ["userId", "createdAt"])
    .vectorIndex("by_embedding", {
      vectorField: "embedding",
      dimensions: 1536,
      filterFields: ["userId", "category"],
    }),

  // ─── AI Insights ───
  aiInsights: defineTable({
    userId: v.id("users"),
    insightType: v.string(), // "preference_pattern" | "criteria_tendency" | "category_trend"
    content: v.string(),
    metadata: v.optional(v.any()),
    generatedAt: v.number(),
  }).index("by_userId", ["userId"]),
});
