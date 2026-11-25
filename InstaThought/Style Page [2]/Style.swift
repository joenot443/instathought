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
  
  /// The presets on offer. Samples in samples.json point into this list by index, so append new
  /// presets at the end. Every pair passes WCAG AA (4.5:1) for body text.
  static let defaultStyles: [Style] = [
    Style(foregroundColor: Color(r: 240, g: 214, b: 187), backgroundColor: Color(r: 53, g: 53, b: 53), fontSize: 28.0, fontName: "SourceSans3-Roman_Regular"),
    Style(foregroundColor: Color(r: 226, g: 223, b: 218), backgroundColor: Color(r: 38, g: 38, b: 38), fontSize: 28.0, fontName: "QuattrocentoSans"),
    Style(foregroundColor: Color(r: 249, g: 246, b: 239), backgroundColor: Color(r: 109, g: 106, b: 101), fontSize: 28.0, fontName: "FanwoodText-Regular"),
    Style(foregroundColor: Color(r: 38, g: 25, b: 17), backgroundColor: Color(r: 249, g: 246, b: 239), fontSize: 28.0, fontName: "QuattrocentoSans"),
    Style(foregroundColor: Color(r: 42, g: 46, b: 47), backgroundColor: Color(r: 220, g: 221, b: 215), fontSize: 28.0, fontName: "LibreBaskerville-Regular"),
    Style(foregroundColor: Color(r: 245, g: 240, b: 236), backgroundColor: Color(r: 0, g: 0, b: 0), fontSize: 28.0, fontName: "Lato-Regular"),
    Style(foregroundColor: Color(r: 33, g: 29, b: 30), backgroundColor: Color(r: 233, g: 230, b: 225), fontSize: 28.0, fontName: "ProzaLibre-Regular"),
    Style(foregroundColor: Color(r: 249, g: 249, b: 249), backgroundColor: Color(r: 51, g: 47, b: 48), fontSize: 28.0, fontName: "EBGaramond-Regular"),
    Style(foregroundColor: Color(r: 235, g: 235, b: 235), backgroundColor: Color(r: 55, g: 66, b: 88), fontSize: 28.0, fontName: "SourceSans3-Roman_Regular"),
    Style(foregroundColor: Color(r: 80, g: 49, b: 47), backgroundColor: Color(r: 219, g: 204, b: 181), fontSize: 28.0, fontName: "Alice-Regular"),
    Style(foregroundColor: Color(r: 219, g: 169, b: 136), backgroundColor: Color(r: 22, g: 44, b: 58), fontSize: 28.0, fontName: "JosefinSansRoman-Regular"),
    Style(foregroundColor: Color(r: 27, g: 59, b: 70), backgroundColor: Color(r: 235, g: 221, b: 212), fontSize: 28.0, fontName: "MontserratRoman-Regular"),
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
    Style(foregroundColor: Color(r: 232, g: 233, b: 240), backgroundColor: Color(r: 48, g: 48, b: 75), fontSize: 28.0, fontName: "Inconsolata-Regular"),
    Style(foregroundColor: Color(r: 0, g: 0, b: 0), backgroundColor: Color(r: 250, g: 201, b: 187), fontSize: 28.0, fontName: "Slabo27px-Regular"),
    Style(foregroundColor: Color(r: 14, g: 21, b: 21), backgroundColor: Color(r: 236, g: 238, b: 240), fontSize: 28.0, fontName: "Ledger-Regular"),
    Style(foregroundColor: Color(r: 248, g: 214, b: 184), backgroundColor: Color(r: 119, g: 56, b: 25), fontSize: 28.0, fontName: "Andika"),
    Style(foregroundColor: Color(r: 249, g: 250, b: 251), backgroundColor: Color(r: 46, g: 46, b: 50), fontSize: 28.0, fontName: "CrimsonText-Regular"),
    Style(foregroundColor: Color(r: 240, g: 228, b: 216), backgroundColor: Color(r: 45, g: 45, b: 43), fontSize: 28.0, fontName: "SourceSerif4-Regular"),
    Style(foregroundColor: Color(r: 230, g: 230, b: 231), backgroundColor: Color(r: 88, g: 74, b: 68), fontSize: 28.0, fontName: "OpenSans-Regular"),
    Style(foregroundColor: Color(r: 0, g: 0, b: 0), backgroundColor: Color(r: 251, g: 242, b: 233), fontSize: 28.0, fontName: "OpenSans-Regular"),
    Style(foregroundColor: Color(r: 249, g: 249, b: 249), backgroundColor: Color(r: 45, g: 45, b: 43), fontSize: 28.0, fontName: "OpenSans-Regular"),
    // From well-known editor palettes, light and dark versions together. Sources and licenses
    // (all MIT or Apache-2.0) are listed in review/styles/index.html.
    Style(foregroundColor: Color(hex: 0x100F0F), backgroundColor: Color(hex: 0xFFFCF0), fontSize: 28.0, fontName: "Charter-Roman"), // Flexoki light
    Style(foregroundColor: Color(hex: 0xCECDC3), backgroundColor: Color(hex: 0x100F0F), fontSize: 28.0, fontName: "Charter-Roman"), // Flexoki dark
    Style(foregroundColor: Color(hex: 0x5B4636), backgroundColor: Color(hex: 0xF4ECD8), fontSize: 28.0, fontName: "Palatino-Roman"), // E-reader sepia
    Style(foregroundColor: Color(hex: 0x586E75), backgroundColor: Color(hex: 0xFDF6E3), fontSize: 28.0, fontName: "SourceSerif4-Regular"), // Solarized light
    Style(foregroundColor: Color(hex: 0x93A1A1), backgroundColor: Color(hex: 0x002B36), fontSize: 28.0, fontName: "SourceSerif4-Regular"), // Solarized dark
    Style(foregroundColor: Color(hex: 0x2E3440), backgroundColor: Color(hex: 0xECEFF4), fontSize: 28.0, fontName: "AvenirNext-Medium"), // Nord
    Style(foregroundColor: Color(hex: 0xD8DEE9), backgroundColor: Color(hex: 0x2E3440), fontSize: 28.0, fontName: "AvenirNext-Medium"), // Nord
    Style(foregroundColor: Color(hex: 0x2E3440), backgroundColor: Color(hex: 0x88C0D0), fontSize: 28.0, fontName: "AvenirNext-Medium"), // Nord
    Style(foregroundColor: Color(hex: 0x464261), backgroundColor: Color(hex: 0xFAF4ED), fontSize: 28.0, fontName: "Lora-Regular"), // Rosé Pine Dawn
    Style(foregroundColor: Color(hex: 0xE0DEF4), backgroundColor: Color(hex: 0x191724), fontSize: 28.0, fontName: "Lora-Regular"), // Rosé Pine
    Style(foregroundColor: Color(hex: 0xEA9A97), backgroundColor: Color(hex: 0x232136), fontSize: 28.0, fontName: "Lora-Regular"), // Rosé Pine Moon
    Style(foregroundColor: Color(hex: 0x3C3836), backgroundColor: Color(hex: 0xFBF1C7), fontSize: 28.0, fontName: "AmericanTypewriter"), // Gruvbox light
    Style(foregroundColor: Color(hex: 0xEBDBB2), backgroundColor: Color(hex: 0x282828), fontSize: 28.0, fontName: "AmericanTypewriter"), // Gruvbox dark
    Style(foregroundColor: Color(hex: 0xFABD2F), backgroundColor: Color(hex: 0x282828), fontSize: 28.0, fontName: "AmericanTypewriter"), // Gruvbox dark, yellow
    Style(foregroundColor: Color(hex: 0x4C4F69), backgroundColor: Color(hex: 0xEFF1F5), fontSize: 28.0, fontName: "Nunito-Regular"), // Catppuccin Latte
    Style(foregroundColor: Color(hex: 0xCDD6F4), backgroundColor: Color(hex: 0x1E1E2E), fontSize: 28.0, fontName: "Nunito-Regular"), // Catppuccin Mocha
    Style(foregroundColor: Color(hex: 0x545464), backgroundColor: Color(hex: 0xF2ECBC), fontSize: 28.0, fontName: "EBGaramond-Regular"), // Kanagawa Lotus
    Style(foregroundColor: Color(hex: 0xDCD7BA), backgroundColor: Color(hex: 0x1F1F28), fontSize: 28.0, fontName: "EBGaramond-Regular"), // Kanagawa Wave
    Style(foregroundColor: Color(hex: 0xD3C6AA), backgroundColor: Color(hex: 0x2D353B), fontSize: 28.0, fontName: "Optima-Regular"), // Everforest dark
    Style(foregroundColor: Color(hex: 0xFF79C6), backgroundColor: Color(hex: 0x282A36), fontSize: 28.0, fontName: "Futura-Medium"), // Dracula
    Style(foregroundColor: Color(hex: 0x1F1F1F), backgroundColor: Color(hex: 0xFFFBEB), fontSize: 28.0, fontName: "Futura-Medium"), // Dracula light
    Style(foregroundColor: Color(hex: 0xC0CAF5), backgroundColor: Color(hex: 0x1A1B26), fontSize: 28.0, fontName: "GillSans"), // Tokyo Night
    Style(foregroundColor: Color(hex: 0x3760BF), backgroundColor: Color(hex: 0xE1E2E7), fontSize: 28.0, fontName: "GillSans"), // Tokyo Night Day
  ]
}

extension Color {
  init(r: Int, g: Int, b: Int) {
    self.init(red: Double(r) / 255.0, green: Double(g) / 255.0, blue: Double(b) / 255.0)
  }

  init(hex: UInt32) {
    self.init(r: Int(hex >> 16 & 0xFF), g: Int(hex >> 8 & 0xFF), b: Int(hex & 0xFF))
  }
}
