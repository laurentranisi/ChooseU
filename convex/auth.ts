import Apple from "@auth/core/providers/apple";
import Google from "@auth/core/providers/google";
import Facebook from "@auth/core/providers/facebook";
import { Password } from "@convex-dev/auth/providers/Password";
import { convexAuth } from "@convex-dev/auth/server";

export const { auth, signIn, signOut, store } = convexAuth({
  providers: [
    Apple,
    Google,
    Facebook,
    Password,
  ],
});
