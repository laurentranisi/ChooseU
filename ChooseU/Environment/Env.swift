import Foundation

enum Env {
    // Replace with your Convex deployment URL after running `npx convex dev`
    #if DEBUG
    static let convexURL = "https://YOUR_DEV_DEPLOYMENT.convex.cloud"
    #else
    static let convexURL = "https://YOUR_PROD_DEPLOYMENT.convex.cloud"
    #endif

    // OAuth Client IDs — fill in after creating apps in Google Cloud Console / Meta Developer Console
    static let googleClientID = "YOUR_GOOGLE_CLIENT_ID.apps.googleusercontent.com"
    static let facebookAppID = "YOUR_FACEBOOK_APP_ID"
}
