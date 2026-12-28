// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "anthropic-api",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Anthropic", targets: ["Anthropic"]),
        .library(name: "Anthropic Agent Sessions", targets: ["Anthropic Agent Sessions"]),
        .library(name: "Anthropic API", targets: ["Anthropic API"]),
        .library(name: "Anthropic Hook", targets: ["Anthropic Hook"]),
        .library(name: "Anthropic HTTP Client", targets: ["Anthropic HTTP Client"]),
        .library(name: "Anthropic Test Support", targets: ["Anthropic Test Support"]),
    ],
    traits: [
        .trait(name: "Agent", description: "Anthropic Agent Sessions: Claude Code's session records as the sessions of agent"),
        .trait(name: "HTTPClient", description: "Anthropic HTTP Client: the origin, the bearer token, the version and the beta header over http-client"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/agent", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/http", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-router", branch: "main", traits: ["Interface", "JSON"]),
        .package(
            url: "https://github.com/rule-codes/http-client",
            branch: "main",
            traits: [.trait(name: "Interface", condition: .when(traits: ["HTTPClient"]))]
        ),
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["Macros"]),
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: ["Macros", "Syntax"]),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6750", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
    ],
    targets: [
        .target(
            name: "Anthropic"
        ),
        .target(
            name: "Anthropic Agent Sessions",
            dependencies: [
                .target(name: "Anthropic"),
                .product(name: "Agent", package: "agent", condition: .when(traits: ["Agent"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Agent"])),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Agent"])),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["Agent"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["Agent"])),
                .product(name: "JSON Standard Library Integration", package: "json", condition: .when(traits: ["Agent"])),
            ]
        ),
        .target(
            name: "Anthropic API",
            dependencies: [
                .target(name: "Anthropic"),
                .product(name: "Interface", package: "interface"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Router JSON", package: "http-router"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Coder Macros", package: "coder"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .target(
            name: "Anthropic Hook",
            dependencies: [
                .target(name: "Anthropic"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "JSON", package: "json"),
                .product(name: "Path", package: "path"),
            ]
        ),
        .target(
            name: "Anthropic HTTP Client",
            dependencies: [
                .target(name: "Anthropic API"),
                .product(name: "HTTP", package: "http", condition: .when(traits: ["HTTPClient"])),
                .product(name: "HTTP Client", package: "http-client", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 6750", package: "ietf-rfc-6750", condition: .when(traits: ["HTTPClient"])),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110", condition: .when(traits: ["HTTPClient"])),
            ]
        ),
        .target(
            name: "Anthropic Test Support",
            dependencies: [
                .target(name: "Anthropic API")
            ]
        ),
        .testTarget(
            name: "Anthropic API Tests",
            dependencies: [
                .target(name: "Anthropic API"),
                .target(name: "Anthropic HTTP Client"),
                .target(name: "Anthropic Test Support"),
                .product(name: "Interface", package: "interface"),
                .product(name: "Interface Test Support", package: "interface"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(
                    name: "HTTP Client",
                    package: "http-client",
                    condition: .when(traits: ["HTTPClient"])
                ),
                .product(
                    name: "HTTP Client Interface",
                    package: "http-client",
                    condition: .when(traits: ["HTTPClient"])
                ),
                .product(name: "Byte", package: "byte"),
                .product(
                    name: "IETF RFC 3986",
                    package: "ietf-rfc-3986",
                    condition: .when(traits: ["HTTPClient"])
                ),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .testTarget(
            name: "Anthropic Agent Sessions Tests",
            dependencies: [
                .product(name: "File System Test Support", package: "file-system", condition: .when(traits: ["Agent"])),
                .target(name: "Anthropic"),
                .target(name: "Anthropic Agent Sessions"),
                .product(name: "Agent", package: "agent", condition: .when(traits: ["Agent"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Agent"])),
            ]
        ),
        .testTarget(
            name: "Anthropic Hook Tests",
            dependencies: [
                .target(name: "Anthropic Hook")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
