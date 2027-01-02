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
        .library(name: "Anthropic API", targets: ["Anthropic API"]),
        .library(name: "Anthropic API Agent Context", targets: ["Anthropic API Agent Context"]),
        .library(name: "Anthropic API Agent Sessions", targets: ["Anthropic API Agent Sessions"]),
        .library(name: "Anthropic API Hook", targets: ["Anthropic API Hook"]),
        .library(name: "Anthropic API HTTP Client", targets: ["Anthropic API HTTP Client"]),
        .library(name: "Anthropic API Test Support", targets: ["Anthropic API Test Support"]),
    ],
    traits: [
        .trait(
            name: "Agent",
            description: "Anthropic API Agent Sessions: Claude Code's session records as the sessions of agent; Anthropic API Agent Context: its hooks as the moments and the context of agent"
        ),
        .trait(
            name: "HTTPClient",
            description: "Anthropic API HTTP Client: the origin, the bearer token, the version and the beta header over http-client",
            enabledTraits: ["Routines"]
        ),
        .trait(name: "Routines", description: "Anthropic API: the contracts and routes of Claude Code's routines"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/agent",
            branch: "main",
            traits: [.trait(name: "Context", condition: .when(traits: ["Agent"]))]
        ),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/kernel", branch: "main"),
        .package(url: "https://github.com/rule-codes/logic", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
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
        .package(url: "https://github.com/rule-codes/clock", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6750", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Anthropic API Agent Context",
            dependencies: [
                .target(name: "Anthropic API Hook"),
                .product(name: "Agent", package: "agent", condition: .when(traits: ["Agent"])),
                .product(name: "Agent Context", package: "agent", condition: .when(traits: ["Agent"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Agent"])),
            ]
        ),
        .target(
            name: "Anthropic API Agent Sessions",
            dependencies: [
                .target(name: "Anthropic API"),
                .product(name: "Agent", package: "agent", condition: .when(traits: ["Agent"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Agent"])),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Agent"])),
                .product(name: "ISO 8601-1", package: "iso-8601-1", condition: .when(traits: ["Agent"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["Agent"])),
                .product(name: "JSON Standard Library Integration", package: "json", condition: .when(traits: ["Agent"])),
                .product(name: "Kernel", package: "kernel", condition: .when(traits: ["Agent"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["Agent"])),
            ]
        ),
        .target(
            name: "Anthropic API",
            dependencies: [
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
            name: "Anthropic API Hook",
            dependencies: [
                .target(name: "Anthropic API"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "JSON", package: "json"),
                .product(name: "Path", package: "path"),
            ]
        ),
        .target(
            name: "Anthropic API HTTP Client",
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
            name: "Anthropic API Test Support",
            dependencies: [
                .target(name: "Anthropic API")
            ]
        ),
        .testTarget(
            name: "Anthropic API Tests",
            dependencies: [
                .target(name: "Anthropic API"),
                .target(name: "Anthropic API HTTP Client"),
                .target(name: "Anthropic API Test Support"),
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
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Anthropic API Agent Context Tests",
            dependencies: [
                .target(name: "Anthropic API Hook"),
                .target(name: "Anthropic API Agent Context"),
                .product(name: "Agent", package: "agent", condition: .when(traits: ["Agent"])),
                .product(name: "Agent Context", package: "agent", condition: .when(traits: ["Agent"])),
                .product(name: "Logic", package: "logic", condition: .when(traits: ["Agent"])),
            ]
        ),
        .testTarget(
            name: "Anthropic API Agent Sessions Tests",
            dependencies: [
                .product(name: "File System Test Support", package: "file-system", condition: .when(traits: ["Agent"])),
                .target(name: "Anthropic API"),
                .target(name: "Anthropic API Agent Sessions"),
                .product(name: "Agent", package: "agent", condition: .when(traits: ["Agent"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Agent"])),
                .product(name: "Clock Concurrency", package: "clock", condition: .when(traits: ["Agent"])),
            ]
        ),
        .testTarget(
            name: "Anthropic API Hook Tests",
            dependencies: [
                .target(name: "Anthropic API Hook")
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
