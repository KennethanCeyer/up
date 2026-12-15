// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "UpIosHost",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(name: "UpIosHost", targets: ["UpIosHost"])
    ],
    targets: [
        .target(
            name: "UpNativeBridge",
            path: "host",
            sources: [],
            publicHeadersPath: "."
        ),
        .target(
            name: "UpIosHost",
            dependencies: ["UpNativeBridge"],
            path: "host",
            exclude: ["UpBridge.h", "module.modulemap"],
            sources: ["UpBridge.swift", "UpSwiftUIHost.swift", "UpUIKitViewController.swift"]
        )
    ]
)
