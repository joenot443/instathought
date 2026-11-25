//
//  Style.swift
//  InstaThought
//
//  Created by Joe Crozier on 9/9/24.
//

import Foundation
import SwiftUI
import Combine

class Style: ObservableObject {
  @Published var foregroundColor: Color
  @Published var backgroundColor: Color
  @Published var fontSize: CGFloat
  @Published var padding: CGFloat
  @Published var verticalPadding: CGFloat
  @Published var lineHeight: CGFloat
  @Published var fontName: String
  @Published var shape: Shape
  @Published var textAlignment: TextAlignmentOption
  
  func newCopy() -> Style {
    Style(foregroundColor: self.foregroundColor, backgroundColor: self.backgroundColor, fontSize: 18.0, padding: 24, verticalPadding: 24, lineHeight: 1.2, fontName: self.fontName, shape: .fullscreen, textAlignment: .left)
  }
  
  var browserStyle: Style {
    Style(foregroundColor: self.foregroundColor, backgroundColor: self.backgroundColor, fontSize: 18.0, padding: 4.0, verticalPadding: 4.0, lineHeight: 1.0, fontName: self.fontName, shape: .fullscreen, textAlignment: .justified)
  }
  
  func scaledTo(scale: CGFloat, padding: CGFloat? = nil) -> Style {
    Style(
      foregroundColor: self.foregroundColor,
      backgroundColor: self.backgroundColor,
      fontSize: self.fontSize * scale,
      padding: padding ?? self.padding * scale,
      verticalPadding: self.verticalPadding * scale,
      lineHeight: self.lineHeight * scale,
      fontName: self.fontName,
      shape: self.shape,
      textAlignment: self.textAlignment
    )
  }
  
  private var cancellables: Set<AnyCancellable> = []
  
  init(foregroundColor: Color, backgroundColor: Color, fontSize: CGFloat, padding: CGFloat = 24, verticalPadding: CGFloat = 24, lineHeight: CGFloat = 1.2, fontName: String = "Helvetica", shape: Shape = .insta, textAlignment: TextAlignmentOption = .left) {
    self.foregroundColor = foregroundColor
    self.backgroundColor = backgroundColor
    self.fontSize = fontSize
    self.padding = padding
    self.verticalPadding = verticalPadding
    self.lineHeight = lineHeight
    self.fontName = fontName
    self.shape = shape
    self.textAlignment = .left
  }
}

enum Shape: CaseIterable {
  case insta, square, fullscreen
  
  mutating func advance() {
    switch self {
    case .insta:
      self = .square
    case .square:
      self = .fullscreen
    case .fullscreen:
      self = .insta
    }
  }
  
  func icon() -> String {
    switch self {
    case .fullscreen:
      return "rectangle.portrait.fill"
    case .insta:
      return "rectangle.portrait.center.inset.filled"
    case .square:
      return "square.fill"
    }
  }

  func name() -> String {
    switch self {
    case .fullscreen:
      return "Fullscreen"
    case .insta:
      return "Insta"
    case .square:
      return "Square"
    }
  }
}

enum TextAlignmentOption: CaseIterable {
  case left, center, right, justified
  
  mutating func advance() {
    switch self {
    case .left:
      self = .center
    case .center:
      self = .right
    case .right:
      self = .justified
    case .justified:
      self = .left
    }
  }
  
  func alignment() -> NSTextAlignment {
    switch self {
    case .left:
      return .left
    case .center:
      return .center
    case .right:
      return .right
    case .justified:
      return .justified
    }
  }
  
  func icon() -> Image {
    switch self {
    case .left:
      return Image(systemName: "text.alignleft")
    case .center:
      return Image(systemName: "text.aligncenter")
    case .right:
      return Image(systemName: "text.alignright")
    case .justified:
      return Image(systemName: "text.justify")
    }
  }

  func name() -> String {
    switch self {
    case .left:
      return "Left"
    case .center:
      return "Center"
    case .right:
      return "Right"
    case .justified:
      return "Justified"
    }
  }
}

extension Style {
  /// New thoughts start in the lavender preset, so the first page already looks finished.
  static var defaultStyle: Style = .init(foregroundColor: Color(r: 37, g: 31, b: 84), backgroundColor: Color(r: 209, g: 200, b: 255), fontSize: 28.0, fontName: "Poppins-Medium")
  
  static var templateStyle: Style { .init(foregroundColor:  UITraitCollection.current.userInterfaceStyle == .dark ? .white.opacity(0.6) : .black.opacity(0.5), backgroundColor: .clear, fontSize: 14.0, padding: 8.0, shape: .fullscreen)
  }
  
  static let defaultPaddings: [CGFloat] = [0, 4, 8, 16, 20, 24, 28,  32, 48, 64, 82, 96, 112, 128, 144, 160, 176, 192, 208, 224, 240, 256, 272, 288, 304, 320, 336, 352, 368, 384, 400, 416, 432, 448, 464]
  
  static let defaultLineHeights: [CGFloat] = [1.0, 1.2, 1.5, 2.0, 2.5, 3.5, 4.0, 5.0]
  
  /// The presets on offer. DEBUG builds launched with `-presets proposed` show the proposed set
  /// instead, so the two can be compared on the same screens.
  static let defaultStyles: [Style] = {
    #if DEBUG
    if PresetSet.isProposed { return proposedStyles }
    #endif
    return currentStyles
  }()

  static let currentStyles: [Style] = [
    Style(foregroundColor: Color(r: 240, g: 214, b: 187), backgroundColor: Color(r: 53, g: 53, b: 53), fontSize: 28.0, fontName: "SourceSans3-Roman_Regular"),
    Style(foregroundColor: Color(r: 226, g: 223, b: 218), backgroundColor: Color(r: 38, g: 38, b: 38), fontSize: 28.0, fontName: "QuattrocentoSans"),
    Style(foregroundColor: Color(r: 249, g: 246, b: 239), backgroundColor: Color(r: 109, g: 106, b: 101), fontSize: 28.0, fontName: "FanwoodText-Regular"),
    Style(foregroundColor: Color(r: 38, g: 25, b: 17), backgroundColor: Color(r: 249, g: 246, b: 239), fontSize: 28.0, fontName: "QuattrocentoSans"),
    Style(foregroundColor: Color(r: 42, g: 46, b: 47), backgroundColor: Color(r: 220, g: 221, b: 215), fontSize: 28.0, fontName: "LibreBaskerville-Regular"),
    Style(foregroundColor: Color(r: 245, g: 240, b: 236), backgroundColor: Color(r: 0, g: 0, b: 0), fontSize: 28.0, fontName: "Lato-Regular"),
    Style(foregroundColor: Color(r: 33, g: 29, b: 30), backgroundColor: Color(r: 233, g: 230, b: 225), fontSize: 28.0, fontName: "ProzaLibre-Regular"),
    Style(foregroundColor: Color(r: 249, g: 249, b: 249), backgroundColor: Color(r: 51, g: 47, b: 48), fontSize: 28.0, fontName: "EBGaramond-Regular"),
    Style(foregroundColor: Color(r: 235, g: 235, b: 235), backgroundColor: Color(r: 55, g: 66, b: 88), fontSize: 28.0, fontName: "SourceSans3-Roman_Regular"),
    Style(foregroundColor: Color(r: 219, g: 204, b: 181), backgroundColor: Color(r: 181, g: 104, b: 76), fontSize: 28.0, fontName: "FaunaOne-Regular"),
    Style(foregroundColor: Color(r: 80, g: 49, b: 47), backgroundColor: Color(r: 219, g: 204, b: 181), fontSize: 28.0, fontName: "Alice-Regular"),
    Style(foregroundColor: Color(r: 219, g: 169, b: 136), backgroundColor: Color(r: 22, g: 44, b: 58), fontSize: 28.0, fontName: "JosefinSansRoman-Regular"),
    Style(foregroundColor: Color(r: 27, g: 59, b: 70), backgroundColor: Color(r: 235, g: 221, b: 212), fontSize: 28.0, fontName: "MontserratRoman-Regular"),
    Style(foregroundColor: Color(r: 219, g: 172, b: 111), backgroundColor: Color(r: 123, g: 51, b: 52), fontSize: 28.0, fontName: "JosefinSansRoman-Regular"),
    Style(foregroundColor: Color(r: 33, g: 29, b: 30), backgroundColor: Color(r: 233, g: 230, b: 225), fontSize: 28.0, fontName: "Roboto-Regular"),
    Style(foregroundColor: Color(r: 85, g: 85, b: 83), backgroundColor: Color(r: 238, g: 221, b: 211), fontSize: 28.0, fontName: "Karla-Regular"),
    Style(foregroundColor: Color(r: 251, g: 245, b: 245), backgroundColor: Color(r: 45, g: 44, b: 42), fontSize: 28.0, fontName: "Merriweather-Regular"),
    Style(foregroundColor: Color(r: 35, g: 31, b: 32), backgroundColor: Color(r: 173, g: 142, b: 121), fontSize: 28.0, fontName: "Nunito-Regular"),
    Style(foregroundColor: Color(r: 15, g: 12, b: 19), backgroundColor: Color(r: 230, g: 225, b: 222), fontSize: 28.0, fontName: "Quicksand-Regular"),
    Style(foregroundColor: Color(r: 235, g: 224, b: 218), backgroundColor: Color(r: 60, g: 53, b: 43), fontSize: 28.0, fontName: "OpenSans-Regular"),
    Style(foregroundColor: Color(r: 101, g: 108, b: 116), backgroundColor: Color(r: 238, g: 237, b: 232), fontSize: 28.0, fontName: "Hind-Medium"),
    Style(foregroundColor: Color(r: 236, g: 232, b: 231), backgroundColor: Color(r: 46, g: 54, b: 65), fontSize: 28.0, fontName: "PTSans-Regular"),
    Style(foregroundColor: Color(r: 221, g: 225, b: 236), backgroundColor: Color(r: 46, g: 54, b: 65), fontSize: 28.0, fontName: "Merriweather-Regular"),
    Style(foregroundColor: Color(r: 55, g: 57, b: 69), backgroundColor: Color(r: 220, g: 221, b: 225), fontSize: 28.0, fontName: "Cardo-Regular"),
    Style(foregroundColor: Color(r: 222, g: 221, b: 221), backgroundColor: Color(r: 15, g: 9, b: 9), fontSize: 28.0, fontName: "CrimsonText-Regular"),
    Style(foregroundColor: Color(r: 245, g: 245, b: 253), backgroundColor: Color(r: 96, g: 77, b: 255), fontSize: 28.0, fontName: "OpenSans-Regular"),
    Style(foregroundColor: Color(r: 253, g: 191, b: 45), backgroundColor: Color(r: 39, g: 39, b: 39), fontSize: 28.0, fontName: "Nunito-Regular"),
    Style(foregroundColor: Color(r: 3, g: 5, b: 4), backgroundColor: Color(r: 151, g: 235, b: 212), fontSize: 28.0, fontName: "Lato-Regular"),
    Style(foregroundColor: Color(r: 37, g: 31, b: 84), backgroundColor: Color(r: 209, g: 200, b: 255), fontSize: 28.0, fontName: "Poppins-Medium"),
    Style(foregroundColor: Color(r: 251, g: 233, b: 234), backgroundColor: Color(r: 251, g: 74, b: 84), fontSize: 28.0, fontName: "SourceSans3-Roman_Regular"),
    Style(foregroundColor: Color(r: 232, g: 233, b: 240), backgroundColor: Color(r: 48, g: 48, b: 75), fontSize: 28.0, fontName: "Inconsolata-Regular"),
    Style(foregroundColor: Color(r: 0, g: 0, b: 0), backgroundColor: Color(r: 250, g: 201, b: 187), fontSize: 28.0, fontName: "Slabo27px-Regular"),
    Style(foregroundColor: Color(r: 14, g: 21, b: 21), backgroundColor: Color(r: 236, g: 238, b: 240), fontSize: 28.0, fontName: "Ledger-Regular"),
    Style(foregroundColor: Color(r: 245, g: 255, b: 254), backgroundColor: Color(r: 73, g: 192, b: 212), fontSize: 28.0, fontName: "PontanoSans-Regular"),
    Style(foregroundColor: Color(r: 248, g: 214, b: 184), backgroundColor: Color(r: 119, g: 56, b: 25), fontSize: 28.0, fontName: "Andika"),
    Style(foregroundColor: Color(r: 249, g: 250, b: 251), backgroundColor: Color(r: 46, g: 46, b: 50), fontSize: 28.0, fontName: "CrimsonText-Regular"),
    Style(foregroundColor: Color(r: 240, g: 228, b: 216), backgroundColor: Color(r: 45, g: 45, b: 43), fontSize: 28.0, fontName: "SourceSerif4-Regular"),
    Style(foregroundColor: Color(r: 255, g: 255, b: 255), backgroundColor: Color(r: 176, g: 168, b: 157), fontSize: 28.0, fontName: "Cantarell-Regular"),
    Style(foregroundColor: Color(r: 230, g: 230, b: 231), backgroundColor: Color(r: 88, g: 74, b: 68), fontSize: 28.0, fontName: "OpenSans-Regular"),
    Style(foregroundColor: Color(r: 174, g: 144, b: 115), backgroundColor: Color(r: 243, g: 242, b: 242), fontSize: 28.0, fontName: "OpenSans-Regular"),
    Style(foregroundColor: Color(r: 0, g: 0, b: 0), backgroundColor: Color(r: 251, g: 242, b: 233), fontSize: 28.0, fontName: "OpenSans-Regular"),
    Style(foregroundColor: Color(r: 249, g: 249, b: 249), backgroundColor: Color(r: 128, g: 132, b: 141), fontSize: 28.0, fontName: "SourceSans3-Roman_Regular"),
    Style(foregroundColor: Color(r: 234, g: 236, b: 248), backgroundColor: Color(r: 205, g: 180, b: 150), fontSize: 28.0, fontName: "Cabin-Regular"),
    Style(foregroundColor: Color(r: 255, g: 255, b: 255), backgroundColor: Color(r: 179, g: 180, b: 184), fontSize: 28.0, fontName: "Cabin-Regular"),
    Style(foregroundColor: Color(r: 249, g: 249, b: 249), backgroundColor: Color(r: 45, g: 45, b: 43), fontSize: 28.0, fontName: "OpenSans-Regular"),
  ]
}

extension Color {
  init(r: Int, g: Int, b: Int) {
    self.init(red: Double(r) / 255.0, green: Double(g) / 255.0, blue: Double(b) / 255.0)
  }
}

// MARK: - Proposed presets

/// One proposed preset: ink on paper in one font, with where its colours come from.
struct PresetSpec {
  let name: String
  let ink: UInt32
  let paper: UInt32
  let font: String
  let source: String

  var style: Style {
    Style(foregroundColor: Color(hex: ink), backgroundColor: Color(hex: paper), fontSize: 28.0, fontName: font)
  }
}

enum PresetSet {
  #if DEBUG
  static let isProposed: Bool = {
    let args = ProcessInfo.processInfo.arguments
    guard let index = args.firstIndex(of: "-presets"), index + 1 < args.count else { return false }
    return args[index + 1] == "proposed"
  }()
  #endif

  /// Light and dark variants sit next to each other. Every pair passes WCAG AA (4.5:1) for body text.
  static let proposed: [PresetSpec] = [
    .init(name: "Lavender", ink: 0x251F54, paper: 0xD1C8FF, font: "Poppins-Medium", source: "Current default"),
    .init(name: "Paper", ink: 0x100F0F, paper: 0xFFFCF0, font: "Charter-Roman", source: "Flexoki light"),
    .init(name: "Paper Night", ink: 0xCECDC3, paper: 0x100F0F, font: "Charter-Roman", source: "Flexoki dark"),
    .init(name: "Sepia", ink: 0x5B4636, paper: 0xF4ECD8, font: "Palatino-Roman", source: "E-reader sepia"),
    .init(name: "Solarized Light", ink: 0x586E75, paper: 0xFDF6E3, font: "SourceSerif4-Regular", source: "Solarized light"),
    .init(name: "Solarized Dark", ink: 0x93A1A1, paper: 0x002B36, font: "SourceSerif4-Regular", source: "Solarized dark"),
    .init(name: "Nord Snow", ink: 0x2E3440, paper: 0xECEFF4, font: "AvenirNext-Medium", source: "Nord"),
    .init(name: "Nord Night", ink: 0xD8DEE9, paper: 0x2E3440, font: "AvenirNext-Medium", source: "Nord"),
    .init(name: "Nord Frost", ink: 0x2E3440, paper: 0x88C0D0, font: "AvenirNext-Medium", source: "Nord"),
    .init(name: "Rosé Pine Dawn", ink: 0x464261, paper: 0xFAF4ED, font: "Lora-Regular", source: "Rosé Pine Dawn"),
    .init(name: "Rosé Pine", ink: 0xE0DEF4, paper: 0x191724, font: "Lora-Regular", source: "Rosé Pine"),
    .init(name: "Rosé Pine Moon", ink: 0xEA9A97, paper: 0x232136, font: "Lora-Regular", source: "Rosé Pine Moon"),
    .init(name: "Gruvbox Light", ink: 0x3C3836, paper: 0xFBF1C7, font: "AmericanTypewriter", source: "Gruvbox light"),
    .init(name: "Gruvbox Dark", ink: 0xEBDBB2, paper: 0x282828, font: "AmericanTypewriter", source: "Gruvbox dark"),
    .init(name: "Gruvbox Gold", ink: 0xFABD2F, paper: 0x282828, font: "AmericanTypewriter", source: "Gruvbox dark"),
    .init(name: "Latte", ink: 0x4C4F69, paper: 0xEFF1F5, font: "Nunito-Regular", source: "Catppuccin Latte"),
    .init(name: "Mocha", ink: 0xCDD6F4, paper: 0x1E1E2E, font: "Nunito-Regular", source: "Catppuccin Mocha"),
    .init(name: "Lotus", ink: 0x545464, paper: 0xF2ECBC, font: "EBGaramond-Regular", source: "Kanagawa Lotus"),
    .init(name: "Wave", ink: 0xDCD7BA, paper: 0x1F1F28, font: "EBGaramond-Regular", source: "Kanagawa Wave"),
    .init(name: "Everforest", ink: 0xD3C6AA, paper: 0x2D353B, font: "Optima-Regular", source: "Everforest dark"),
    .init(name: "Dracula", ink: 0xFF79C6, paper: 0x282A36, font: "Futura-Medium", source: "Dracula"),
    .init(name: "Alucard", ink: 0x1F1F1F, paper: 0xFFFBEB, font: "Futura-Medium", source: "Dracula light"),
    .init(name: "Tokyo Night", ink: 0xC0CAF5, paper: 0x1A1B26, font: "GillSans", source: "Tokyo Night"),
    .init(name: "Tokyo Day", ink: 0x3760BF, paper: 0xE1E2E7, font: "GillSans", source: "Tokyo Night Day"),
    .init(name: "Mint", ink: 0x030504, paper: 0x97EBD4, font: "Lato-Regular", source: "Current, kept"),
    .init(name: "Blush", ink: 0x000000, paper: 0xFAC9BB, font: "Slabo27px-Regular", source: "Current, kept"),
    .init(name: "Coral", ink: 0xFFF5F5, paper: 0xC8102E, font: "SourceSans3-Roman_Regular", source: "Current, fixed"),
    .init(name: "Lagoon", ink: 0x0B2E3A, paper: 0x49C0D4, font: "PontanoSans-Regular", source: "Current, fixed"),
    .init(name: "Indigo", ink: 0xF5F5FD, paper: 0x604DFF, font: "OpenSans-Regular", source: "Current, kept"),
    .init(name: "Midnight Peach", ink: 0xDBA988, paper: 0x162C3A, font: "JosefinSansRoman-Regular", source: "Current, kept"),
    .init(name: "Rust", ink: 0xF8D6B8, paper: 0x773819, font: "Andika", source: "Current, kept"),
    .init(name: "Harbour", ink: 0x1B3B46, paper: 0xEBDDD4, font: "MontserratRoman-Regular", source: "Current, kept"),
    .init(name: "Parchment", ink: 0x50312F, paper: 0xDBCCB5, font: "Alice-Regular", source: "Current, kept"),
    .init(name: "Slate", ink: 0xE8E9F0, paper: 0x30304B, font: "Inconsolata-Regular", source: "Current, kept"),
    .init(name: "Stone", ink: 0x2A2E2F, paper: 0xDCDDD7, font: "LibreBaskerville-Regular", source: "Current, kept"),
    .init(name: "Charcoal", ink: 0xF0D6BB, paper: 0x353535, font: "SourceSans3-Roman_Regular", source: "Current, kept"),
  ]

  /// For comparing samples: the proposed preset each current preset index would become.
  static let replacement: [Int: String] = [
    0: "Charcoal", 2: "Wave", 4: "Stone", 7: "Rosé Pine", 8: "Nord Night", 9: "Rust", 10: "Parchment",
    11: "Midnight Peach", 12: "Harbour", 13: "Gruvbox Gold", 14: "Paper", 15: "Sepia", 16: "Dracula",
    18: "Latte", 21: "Tokyo Night", 23: "Lotus", 24: "Paper Night", 25: "Indigo", 26: "Gruvbox Gold",
    28: "Lavender", 29: "Coral", 31: "Blush", 32: "Nord Snow", 33: "Lagoon", 34: "Rust", 35: "Mocha",
    36: "Solarized Dark", 38: "Everforest", 39: "Solarized Light", 40: "Gruvbox Light", 41: "Nord Frost",
    42: "Rosé Pine Dawn", 44: "Rosé Pine Moon",
  ]

  /// The index in `Style.defaultStyles` a sample's preset index points to in the active set.
  static func index(forSamplePreset preset: Int) -> Int {
    #if DEBUG
    if isProposed {
      let name = replacement[preset] ?? "Lavender"
      return proposed.firstIndex { $0.name == name } ?? 0
    }
    #endif
    return preset
  }
}

extension Style {
  static let proposedStyles: [Style] = PresetSet.proposed.map(\.style)
}

extension Color {
  init(hex: UInt32) {
    self.init(r: Int(hex >> 16 & 0xFF), g: Int(hex >> 8 & 0xFF), b: Int(hex & 0xFF))
  }
}
