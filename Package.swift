// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MKLoRaWANCTSwift",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        .library(
            name: "MKLoRaWANCTSwiftSDK",
            targets: ["MKLoRaWANCTSwiftSDK"]
        ),
        .library(
            name: "MKLoRaWANCTSwift",
            targets: ["MKLoRaWANCTSwift"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/SnapKit/SnapKit.git", .upToNextMajor(from: "5.6.0")),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKBaseSwiftModule.git", from: "1.1.2"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftCustomUI.git", from: "1.0.9"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftBleModule.git", from: "1.1.3"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKLoRaSwiftCommonModule.git", from: "1.0.4"),
        .package(url: "https://github.com/hackiftekhar/IQKeyboardManager.git", from: "6.5.9"),
    ],
    targets: [
        .target(
            name: "MKLoRaWANCTSwift",
            dependencies: [
                "MKLoRaWANCTSwiftSDK",
                .product(name: "SnapKit", package: "SnapKit"),
                .product(name: "MKBaseSwiftModule", package: "MKBaseSwiftModule"),
                .product(name: "MKSwiftCustomUI", package: "MKSwiftCustomUI"),
                .product(name: "MKSwiftBleModule", package: "MKSwiftBleModule"),
                .product(name: "MKLoRaSwiftCommonModule", package: "MKLoRaSwiftCommonModule"),
                .product(name: "IQKeyboardManagerSwift", package: "IQKeyboardManager"),
            ],
            path: "Sources/MKLoRaWANCTSwift",
            exclude: ["SDK"],
            // CT 模块的设备端没有 Payload Content / SynData 相关能力（OC 侧既无对应页面也无 SDK 接口），
            // 这两个目录下的模型不参与编译
            resources: [
                .process("Assets")
            ],
            swiftSettings: [
                .define("DEBUG", .when(configuration: .debug))
            ],
            linkerSettings: [
                .linkedLibrary("sqlite3"),
                .linkedFramework("Foundation"),
                .linkedFramework("UIKit"),
                .linkedFramework("CoreBluetooth")
            ]
        ),
        .target(
            name: "MKLoRaWANCTSwiftSDK",
            dependencies: [
                .product(name: "MKSwiftBleModule", package: "MKSwiftBleModule"),
            ],
            path: "Sources/MKLoRaWANCTSwift/SDK",
            swiftSettings: [
                .define("DEBUG", .when(configuration: .debug))
            ],
            linkerSettings: [
                .linkedFramework("Foundation"),
                .linkedFramework("CoreBluetooth")
            ]
        ),
    ],
    swiftLanguageModes: [.v5]
)
