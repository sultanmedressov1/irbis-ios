// Package.swift
// Этот файл НЕ нужен если создаёшь проект через Xcode UI.
// Используй его ТОЛЬКО если создаёшь командной строкой.
// Для Xcode: добавляй зависимости через File → Add Package Dependencies

// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "IrbisENT",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "IrbisENT", targets: ["IrbisENT"]),
    ],
    dependencies: [
        // Google Mobile Ads (AdMob)
        // Добавь в Xcode: File → Add Package Dependencies
        // URL: https://github.com/googleads/swift-package-manager-google-mobile-ads
        .package(
            url: "https://github.com/googleads/swift-package-manager-google-mobile-ads",
            from: "11.0.0"
        ),
    ],
    targets: [
        .target(
            name: "IrbisENT",
            dependencies: [
                .product(name: "GoogleMobileAds",
                         package: "swift-package-manager-google-mobile-ads"),
            ],
            resources: [
                .process("Resources/questions.json"),
            ]
        ),
    ]
)
