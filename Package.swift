// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PDFTOCBuilder",
    platforms: [
        .macOS("11.0")
    ],
    products: [
        .library(
            name: "PDFTOCBuilder",
            targets: ["PDFTOCBuilder"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "PDFTOCBuilder",
            dependencies: [],
            path: "Sources",
            resources: [
                .copy("Resources/pdf_toc_builder_arm64"),
                .copy("Resources/pdf_toc_builder_x86_64"),
            ]
        ),
        .testTarget(
            name: "PDFTOCBuilderTests",
            dependencies: ["PDFTOCBuilder"],
            path: "Tests"
        ),
    ]
)
