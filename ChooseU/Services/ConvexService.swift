import Foundation
import ConvexMobile

/// Global Convex client — single instance for app lifetime.
/// Uses ConvexClientWithAuth for authenticated access.
let convex = ConvexClient(deploymentUrl: Env.convexURL)
