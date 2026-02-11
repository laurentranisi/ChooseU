import { query, mutation, internalQuery } from "./_generated/server";
import { v } from "convex/values";

export const getProfile = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return null;
    return await ctx.db
      .query("userProfiles")
      .withIndex("by_userId", (q) => q.eq("userId", identity.subject as any))
      .unique();
  },
});

export const createOrUpdateProfile = mutation({
  args: {
    displayName: v.optional(v.string()),
    isGuest: v.boolean(),
    defaultCriteria: v.optional(v.array(v.string())),
    aiPersonalization: v.optional(
      v.object({
        enabled: v.boolean(),
        learningLevel: v.string(),
      })
    ),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Not authenticated");

    const userId = identity.subject as any;
    const existing = await ctx.db
      .query("userProfiles")
      .withIndex("by_userId", (q) => q.eq("userId", userId))
      .unique();

    if (existing) {
      await ctx.db.patch(existing._id, {
        displayName: args.displayName,
        defaultCriteria: args.defaultCriteria,
        aiPersonalization: args.aiPersonalization,
      });
      return existing._id;
    }

    return await ctx.db.insert("userProfiles", {
      userId,
      displayName: args.displayName,
      isGuest: args.isGuest,
      defaultCriteria: args.defaultCriteria,
      aiPersonalization: args.aiPersonalization,
      createdAt: Date.now(),
    });
  },
});

// ─── Internal query (used by AI actions) ───
export const getProfileInternal = internalQuery({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    return await ctx.db
      .query("userProfiles")
      .withIndex("by_userId", (q) => q.eq("userId", args.userId))
      .unique();
  },
});

export const updateDefaultCriteria = mutation({
  args: {
    criteria: v.array(v.string()),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Not authenticated");

    const userId = identity.subject as any;
    const profile = await ctx.db
      .query("userProfiles")
      .withIndex("by_userId", (q) => q.eq("userId", userId))
      .unique();

    if (!profile) throw new Error("Profile not found");

    await ctx.db.patch(profile._id, {
      defaultCriteria: args.criteria,
    });
  },
});

export const updateAIPersonalization = mutation({
  args: {
    enabled: v.boolean(),
    learningLevel: v.string(),
  },
  handler: async (ctx, args) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) throw new Error("Not authenticated");

    const userId = identity.subject as any;
    const profile = await ctx.db
      .query("userProfiles")
      .withIndex("by_userId", (q) => q.eq("userId", userId))
      .unique();

    if (!profile) throw new Error("Profile not found");

    await ctx.db.patch(profile._id, {
      aiPersonalization: {
        enabled: args.enabled,
        learningLevel: args.learningLevel,
      },
    });
  },
});
