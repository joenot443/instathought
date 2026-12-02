//
//  AboutView.swift
//  InstaThought
//
//  The About sheet: the version, credits for the colour palettes and fonts the presets use,
//  and the full text of every licence they come under. Opened by tapping the wordmark.
//

import SwiftUI

struct AboutView: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack {
        Text("About").font(Cloud.font(28, .black))
        Spacer()
        Button("Done") { dismiss() }
          .buttonStyle(CloudChipStyle())
      }
      .foregroundStyle(Cloud.night)
      .padding(.horizontal, 20)
      .padding(.top, 22)
      .padding(.bottom, 14)

      ScrollView {
        VStack(alignment: .leading, spacing: 22) {
          appHeader

          section("Colours", intro: "Many presets borrow their colours from these open-source palettes. Thank you to their makers. All are used under the MIT License.") {
            ForEach(Acknowledgements.palettes) { palette in
              CreditRow(name: palette.name, notice: palette.notice, link: palette.link)
            }
          }

          section("Fonts", intro: "The bundled fonts are used under the SIL Open Font License 1.1, except Roboto, which is used under the Apache License 2.0.") {
            ForEach(Acknowledgements.fonts) { font in
              CreditRow(name: font.name, notice: "\(font.notice). \(font.license.title).", link: nil)
            }
          }

          section("Licences", intro: nil) {
            ForEach(LicenseKind.allCases) { kind in
              LicenseRow(kind: kind)
            }
          }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 32)
      }
    }
    .background(Cloud.sky.ignoresSafeArea())
    .presentationDragIndicator(.visible)
  }

  private var appHeader: some View {
    HStack(spacing: 14) {
      Image("icon_1024")
        .resizable()
        .frame(width: 56, height: 56)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Cloud.night, lineWidth: Cloud.line))
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 2) {
        Text("InstaThought").font(Cloud.font(22, .black)).foregroundStyle(Cloud.night)
        Text("Version \(Self.version)").font(Cloud.font(15, .semibold)).foregroundStyle(Cloud.quiet)
      }
    }
    .accessibilityElement(children: .combine)
  }

  private static var version: String {
    let info = Bundle.main.infoDictionary
    let short = info?["CFBundleShortVersionString"] as? String ?? "?"
    let build = info?["CFBundleVersion"] as? String ?? "?"
    return "\(short) (\(build))"
  }

  private func section<Content: View>(_ title: String, intro: String?, @ViewBuilder content: () -> Content) -> some View {
    VStack(alignment: .leading, spacing: 10) {
      Text(title).font(Cloud.font(20, .black)).foregroundStyle(Cloud.night)
        .accessibilityAddTraits(.isHeader)
      if let intro {
        Text(intro).font(Cloud.font(15, .semibold)).foregroundStyle(Cloud.quiet)
          .fixedSize(horizontal: false, vertical: true)
      }
      VStack(alignment: .leading, spacing: 0) {
        content()
      }
      .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Cloud.white))
      .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Cloud.stroke, lineWidth: Cloud.controlLine))
    }
  }
}

private struct CreditRow: View {
  let name: String
  let notice: String
  let link: URL?

  var body: some View {
    VStack(alignment: .leading, spacing: 3) {
      Text(name).font(Cloud.font(16, .bold)).foregroundStyle(Cloud.night)
      Text(notice).font(.system(size: 13)).foregroundStyle(Cloud.quiet)
        .fixedSize(horizontal: false, vertical: true)
      if let link {
        Link((link.host() ?? "") + link.path(), destination: link)
          .font(Cloud.font(14, .bold))
          .foregroundStyle(Cloud.night)
          .underline()
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.horizontal, 14)
    .padding(.vertical, 10)
    .overlay(alignment: .bottom) {
      Rectangle().fill(Cloud.quiet.opacity(0.2)).frame(height: 1).padding(.horizontal, 14)
    }
    .accessibilityElement(children: .combine)
  }
}

/// One licence, collapsed to its title until tapped.
private struct LicenseRow: View {
  let kind: LicenseKind
  @State private var isExpanded = false

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Button {
        Cloud.tick()
        withAnimation(.snappy(duration: 0.2)) { isExpanded.toggle() }
      } label: {
        HStack {
          Text(kind.title).font(Cloud.font(16, .bold))
          Spacer()
          Image(systemName: "chevron.down")
            .font(.system(size: 14, weight: .bold))
            .rotationEffect(.degrees(isExpanded ? 180 : 0))
        }
        .foregroundStyle(Cloud.night)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")

      if isExpanded {
        Text(kind.text)
          .font(.system(size: 12, design: .monospaced))
          .foregroundStyle(Cloud.night)
          .textSelection(.enabled)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.horizontal, 14)
          .padding(.bottom, 14)
      }
    }
  }
}

// MARK: - Data

enum LicenseKind: String, CaseIterable, Identifiable {
  case mit, ofl, apache

  var id: String { rawValue }

  var title: String {
    switch self {
    case .mit: return "MIT License"
    case .ofl: return "SIL Open Font License 1.1"
    case .apache: return "Apache License 2.0"
    }
  }

  var text: String {
    switch self {
    case .mit: return LicenseText.mit
    case .ofl: return LicenseText.ofl
    case .apache: return LicenseText.apache
    }
  }
}

enum Acknowledgements {
  struct Palette: Identifiable {
    let name: String
    let notice: String
    let link: URL?
    var id: String { name }
  }

  struct FontCredit: Identifiable {
    let name: String
    let notice: String
    let license: LicenseKind
    var id: String { name }
  }

  /// The palettes the presets' colours come from. Flexoki asks for a link back.
  static let palettes: [Palette] = [
    .init(name: "Flexoki", notice: "Copyright (c) 2023 Steph Ango", link: URL(string: "https://stephango.com/flexoki")),
    .init(name: "Solarized", notice: "Copyright (c) 2011 Ethan Schoonover", link: nil),
    .init(name: "Nord", notice: "Copyright (c) 2016-present Sven Greb", link: nil),
    .init(name: "Rosé Pine", notice: "Copyright (c) mvllow and Rosé Pine", link: nil),
    .init(name: "Gruvbox", notice: "Pavel Pertsev", link: nil),
    .init(name: "Catppuccin", notice: "Copyright (c) 2021 Catppuccin", link: nil),
    .init(name: "Kanagawa", notice: "Copyright (c) 2021 Tommaso Laurenzi", link: nil),
    .init(name: "Everforest", notice: "Copyright (c) 2019 sainnhe", link: nil),
    .init(name: "Dracula", notice: "Copyright (c) 2023 Dracula Theme", link: nil),
    .init(name: "Tokyo Night", notice: "Copyright (c) 2018-present Enkia", link: nil),
  ]

  /// Every bundled font, with the copyright notice from its own name table.
  static let fonts: [FontCredit] = [
    .init(name: "Alice", notice: "Copyright 2011 The Alice Project Authors (https://github.com/cyrealtype/Alice)", license: .ofl),
    .init(name: "Andika", notice: "Copyright (c) 2004-2022 SIL International", license: .ofl),
    .init(name: "Cabin", notice: "Copyright 2018 The Cabin Project Authors (https://github.com/impallari/Cabin)", license: .ofl),
    .init(name: "Cantarell", notice: "Copyright 2009 The Cantarell Project Authors (https://github.com/davelab6/cantarell)", license: .ofl),
    .init(name: "Cardo", notice: "Copyright (c) 2002-2011, David J. Perry (hospes02@scholarsfonts.net)", license: .ofl),
    .init(name: "Crimson Text", notice: "Copyright 2010 The Crimson Text Project Authors (https://github.com/googlefonts/Crimson)", license: .ofl),
    .init(name: "EB Garamond", notice: "Copyright 2017 The EB Garamond Project Authors (https://github.com/octaviopardo/EBGaramond12)", license: .ofl),
    .init(name: "Fanwood Text", notice: "Copyright (c) 2011, Barry Schwartz (chemoelectric@chemoelectric.org)", license: .ofl),
    .init(name: "Fauna One", notice: "Copyright 2013 The Fauna One Project Authors (https://github.com/etunni/fauna-one) with Reserved Font Name 'Fauna'", license: .ofl),
    .init(name: "Hind", notice: "Copyright (c) 2014 Indian Type Foundry (info@indiantypefoundry.com)", license: .ofl),
    .init(name: "Inconsolata", notice: "Copyright 2006 The Inconsolata Project Authors (https://github.com/cyrealtype/Inconsolata)", license: .ofl),
    .init(name: "Josefin Sans", notice: "Copyright 2010 The Josefin Sans Project Authors (https://github.com/ThomasJockin/JosefinSansFont-master), with Reserved Font Name \"Josefin Sans\"", license: .ofl),
    .init(name: "Karla", notice: "Copyright 2019 The Karla Project Authors (https://github.com/googlefonts/karla)", license: .ofl),
    .init(name: "Lato", notice: "Copyright (c) 2010-2011 by tyPoland Lukasz Dziedzic with Reserved Font Name \"Lato\". Licensed under the SIL Open Font License, Version 1.1", license: .ofl),
    .init(name: "Ledger", notice: "Copyright (c) 2011, Denis Masharov <denis.masharov@gmail.com>", license: .ofl),
    .init(name: "Libre Baskerville", notice: "Copyright (c) 2012, Pablo Impallari (www.impallari.com|impallari@gmail.com), Copyright (c) 2012, Rodrigo Fuenzalida (www.rfuenzalida.com|hello@rfuenzalida.com), with Reserved Font Name Libre Baskerville", license: .ofl),
    .init(name: "Lora", notice: "Copyright 2011 The Lora Project Authors (https://github.com/cyrealtype/Lora-Cyrillic), with Reserved Font Name \"Lora\"", license: .ofl),
    .init(name: "Merriweather", notice: "Copyright 2016 The Merriweather Project Authors (https://github.com/EbenSorkin/Merriweather), with Reserved Font Name \"Merriweather\"", license: .ofl),
    .init(name: "Montserrat", notice: "Copyright 2011 The Montserrat Project Authors (https://github.com/JulietaUla/Montserrat)", license: .ofl),
    .init(name: "Mulish", notice: "Copyright 2016 The Mulish Project Authors (https://github.com/googlefonts/mulish)", license: .ofl),
    .init(name: "Nunito", notice: "Copyright 2014 The Nunito Project Authors (https://github.com/googlefonts/nunito)", license: .ofl),
    .init(name: "Open Sans", notice: "Copyright 2020 The Open Sans Project Authors (https://github.com/googlefonts/opensans)", license: .ofl),
    .init(name: "Playfair Display", notice: "Copyright 2017 The Playfair Display Project Authors (https://github.com/clauseggers/Playfair-Display), with Reserved Font Name \"Playfair Display\"", license: .ofl),
    .init(name: "Pontano Sans", notice: "Copyright 2012 The Pontano Sans Project Authors (https://github.com/googlefonts/PontanoSansFont)", license: .ofl),
    .init(name: "Poppins", notice: "Copyright 2020 The Poppins Project Authors (https://github.com/itfoundry/Poppins)", license: .ofl),
    .init(name: "Proza Libre", notice: "Copyright (c) 2015 by Jasper de Waard. All rights reserved", license: .ofl),
    .init(name: "PT Sans", notice: "Copyright © 2009 ParaType Ltd. All rights reserved", license: .ofl),
    .init(name: "Quattrocento Sans", notice: "Copyright (c) 2011, Pablo Impallari (www.impallari.com|impallari@gmail.com), Copyright (c) 2011, Igino Marini. (www.ikern.com|mail@iginomarini.com), Copyright (c) 2011, Brenda Gallo. (gbrenda1987@gmail.com), with Reserved Font Name Quattrocento Sans", license: .ofl),
    .init(name: "Quicksand", notice: "Copyright 2019 The Quicksand Project Authors (https://github.com/andrew-paglinawan/QuicksandFamily.git), with Reserved Font Name \"Quicksand\"", license: .ofl),
    .init(name: "Roboto", notice: "Copyright 2011 Google Inc. All Rights Reserved", license: .apache),
    .init(name: "Slabo 27px", notice: "Copyright (c) 2013, Tiro Typeworks Ltd (www.tiro.com)", license: .ofl),
    .init(name: "Source Sans 3", notice: "© 2023 Adobe (http://www.adobe.com/), with Reserved Font Name ‘Source’", license: .ofl),
    .init(name: "Source Serif 4", notice: "© 2014 - 2021 Adobe Systems Incorporated (http://www.adobe.com/), with Reserved Font Name ‘Source’", license: .ofl),
  ]
}

/// The licence texts, verbatim. MIT: kepano/flexoki LICENSE (each palette's own copyright line is
/// listed above). OFL: google/fonts. Apache: apache.org/licenses/LICENSE-2.0.txt.
enum LicenseText {
  static let mit = #"""
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
"""#

  static let ofl = #"""
This Font Software is licensed under the SIL Open Font License, Version 1.1.
This license is copied below, and is also available with a FAQ at:
http://scripts.sil.org/OFL


-----------------------------------------------------------
SIL OPEN FONT LICENSE Version 1.1 - 26 February 2007
-----------------------------------------------------------

PREAMBLE
The goals of the Open Font License (OFL) are to stimulate worldwide
development of collaborative font projects, to support the font creation
efforts of academic and linguistic communities, and to provide a free and
open framework in which fonts may be shared and improved in partnership
with others.

The OFL allows the licensed fonts to be used, studied, modified and
redistributed freely as long as they are not sold by themselves. The
fonts, including any derivative works, can be bundled, embedded, 
redistributed and/or sold with any software provided that any reserved
names are not used by derivative works. The fonts and derivatives,
however, cannot be released under any other type of license. The
requirement for fonts to remain under this license does not apply
to any document created using the fonts or their derivatives.

DEFINITIONS
"Font Software" refers to the set of files released by the Copyright
Holder(s) under this license and clearly marked as such. This may
include source files, build scripts and documentation.

"Reserved Font Name" refers to any names specified as such after the
copyright statement(s).

"Original Version" refers to the collection of Font Software components as
distributed by the Copyright Holder(s).

"Modified Version" refers to any derivative made by adding to, deleting,
or substituting -- in part or in whole -- any of the components of the
Original Version, by changing formats or by porting the Font Software to a
new environment.

"Author" refers to any designer, engineer, programmer, technical
writer or other person who contributed to the Font Software.

PERMISSION & CONDITIONS
Permission is hereby granted, free of charge, to any person obtaining
a copy of the Font Software, to use, study, copy, merge, embed, modify,
redistribute, and sell modified and unmodified copies of the Font
Software, subject to the following conditions:

1) Neither the Font Software nor any of its individual components,
in Original or Modified Versions, may be sold by itself.

2) Original or Modified Versions of the Font Software may be bundled,
redistributed and/or sold with any software, provided that each copy
contains the above copyright notice and this license. These can be
included either as stand-alone text files, human-readable headers or
in the appropriate machine-readable metadata fields within text or
binary files as long as those fields can be easily viewed by the user.

3) No Modified Version of the Font Software may use the Reserved Font
Name(s) unless explicit written permission is granted by the corresponding
Copyright Holder. This restriction only applies to the primary font name as
presented to the users.

4) The name(s) of the Copyright Holder(s) or the Author(s) of the Font
Software shall not be used to promote, endorse or advertise any
Modified Version, except to acknowledge the contribution(s) of the
Copyright Holder(s) and the Author(s) or with their explicit written
permission.

5) The Font Software, modified or unmodified, in part or in whole,
must be distributed entirely under this license, and must not be
distributed under any other license. The requirement for fonts to
remain under this license does not apply to any document created
using the Font Software.

TERMINATION
This license becomes null and void if any of the above conditions are
not met.

DISCLAIMER
THE FONT SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO ANY WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT
OF COPYRIGHT, PATENT, TRADEMARK, OR OTHER RIGHT. IN NO EVENT SHALL THE
COPYRIGHT HOLDER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
INCLUDING ANY GENERAL, SPECIAL, INDIRECT, INCIDENTAL, OR CONSEQUENTIAL
DAMAGES, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF THE USE OR INABILITY TO USE THE FONT SOFTWARE OR FROM
OTHER DEALINGS IN THE FONT SOFTWARE.
"""#

  static let apache = #"""

                                 Apache License
                           Version 2.0, January 2004
                        http://www.apache.org/licenses/

   TERMS AND CONDITIONS FOR USE, REPRODUCTION, AND DISTRIBUTION

   1. Definitions.

      "License" shall mean the terms and conditions for use, reproduction,
      and distribution as defined by Sections 1 through 9 of this document.

      "Licensor" shall mean the copyright owner or entity authorized by
      the copyright owner that is granting the License.

      "Legal Entity" shall mean the union of the acting entity and all
      other entities that control, are controlled by, or are under common
      control with that entity. For the purposes of this definition,
      "control" means (i) the power, direct or indirect, to cause the
      direction or management of such entity, whether by contract or
      otherwise, or (ii) ownership of fifty percent (50%) or more of the
      outstanding shares, or (iii) beneficial ownership of such entity.

      "You" (or "Your") shall mean an individual or Legal Entity
      exercising permissions granted by this License.

      "Source" form shall mean the preferred form for making modifications,
      including but not limited to software source code, documentation
      source, and configuration files.

      "Object" form shall mean any form resulting from mechanical
      transformation or translation of a Source form, including but
      not limited to compiled object code, generated documentation,
      and conversions to other media types.

      "Work" shall mean the work of authorship, whether in Source or
      Object form, made available under the License, as indicated by a
      copyright notice that is included in or attached to the work
      (an example is provided in the Appendix below).

      "Derivative Works" shall mean any work, whether in Source or Object
      form, that is based on (or derived from) the Work and for which the
      editorial revisions, annotations, elaborations, or other modifications
      represent, as a whole, an original work of authorship. For the purposes
      of this License, Derivative Works shall not include works that remain
      separable from, or merely link (or bind by name) to the interfaces of,
      the Work and Derivative Works thereof.

      "Contribution" shall mean any work of authorship, including
      the original version of the Work and any modifications or additions
      to that Work or Derivative Works thereof, that is intentionally
      submitted to Licensor for inclusion in the Work by the copyright owner
      or by an individual or Legal Entity authorized to submit on behalf of
      the copyright owner. For the purposes of this definition, "submitted"
      means any form of electronic, verbal, or written communication sent
      to the Licensor or its representatives, including but not limited to
      communication on electronic mailing lists, source code control systems,
      and issue tracking systems that are managed by, or on behalf of, the
      Licensor for the purpose of discussing and improving the Work, but
      excluding communication that is conspicuously marked or otherwise
      designated in writing by the copyright owner as "Not a Contribution."

      "Contributor" shall mean Licensor and any individual or Legal Entity
      on behalf of whom a Contribution has been received by Licensor and
      subsequently incorporated within the Work.

   2. Grant of Copyright License. Subject to the terms and conditions of
      this License, each Contributor hereby grants to You a perpetual,
      worldwide, non-exclusive, no-charge, royalty-free, irrevocable
      copyright license to reproduce, prepare Derivative Works of,
      publicly display, publicly perform, sublicense, and distribute the
      Work and such Derivative Works in Source or Object form.

   3. Grant of Patent License. Subject to the terms and conditions of
      this License, each Contributor hereby grants to You a perpetual,
      worldwide, non-exclusive, no-charge, royalty-free, irrevocable
      (except as stated in this section) patent license to make, have made,
      use, offer to sell, sell, import, and otherwise transfer the Work,
      where such license applies only to those patent claims licensable
      by such Contributor that are necessarily infringed by their
      Contribution(s) alone or by combination of their Contribution(s)
      with the Work to which such Contribution(s) was submitted. If You
      institute patent litigation against any entity (including a
      cross-claim or counterclaim in a lawsuit) alleging that the Work
      or a Contribution incorporated within the Work constitutes direct
      or contributory patent infringement, then any patent licenses
      granted to You under this License for that Work shall terminate
      as of the date such litigation is filed.

   4. Redistribution. You may reproduce and distribute copies of the
      Work or Derivative Works thereof in any medium, with or without
      modifications, and in Source or Object form, provided that You
      meet the following conditions:

      (a) You must give any other recipients of the Work or
          Derivative Works a copy of this License; and

      (b) You must cause any modified files to carry prominent notices
          stating that You changed the files; and

      (c) You must retain, in the Source form of any Derivative Works
          that You distribute, all copyright, patent, trademark, and
          attribution notices from the Source form of the Work,
          excluding those notices that do not pertain to any part of
          the Derivative Works; and

      (d) If the Work includes a "NOTICE" text file as part of its
          distribution, then any Derivative Works that You distribute must
          include a readable copy of the attribution notices contained
          within such NOTICE file, excluding those notices that do not
          pertain to any part of the Derivative Works, in at least one
          of the following places: within a NOTICE text file distributed
          as part of the Derivative Works; within the Source form or
          documentation, if provided along with the Derivative Works; or,
          within a display generated by the Derivative Works, if and
          wherever such third-party notices normally appear. The contents
          of the NOTICE file are for informational purposes only and
          do not modify the License. You may add Your own attribution
          notices within Derivative Works that You distribute, alongside
          or as an addendum to the NOTICE text from the Work, provided
          that such additional attribution notices cannot be construed
          as modifying the License.

      You may add Your own copyright statement to Your modifications and
      may provide additional or different license terms and conditions
      for use, reproduction, or distribution of Your modifications, or
      for any such Derivative Works as a whole, provided Your use,
      reproduction, and distribution of the Work otherwise complies with
      the conditions stated in this License.

   5. Submission of Contributions. Unless You explicitly state otherwise,
      any Contribution intentionally submitted for inclusion in the Work
      by You to the Licensor shall be under the terms and conditions of
      this License, without any additional terms or conditions.
      Notwithstanding the above, nothing herein shall supersede or modify
      the terms of any separate license agreement you may have executed
      with Licensor regarding such Contributions.

   6. Trademarks. This License does not grant permission to use the trade
      names, trademarks, service marks, or product names of the Licensor,
      except as required for reasonable and customary use in describing the
      origin of the Work and reproducing the content of the NOTICE file.

   7. Disclaimer of Warranty. Unless required by applicable law or
      agreed to in writing, Licensor provides the Work (and each
      Contributor provides its Contributions) on an "AS IS" BASIS,
      WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or
      implied, including, without limitation, any warranties or conditions
      of TITLE, NON-INFRINGEMENT, MERCHANTABILITY, or FITNESS FOR A
      PARTICULAR PURPOSE. You are solely responsible for determining the
      appropriateness of using or redistributing the Work and assume any
      risks associated with Your exercise of permissions under this License.

   8. Limitation of Liability. In no event and under no legal theory,
      whether in tort (including negligence), contract, or otherwise,
      unless required by applicable law (such as deliberate and grossly
      negligent acts) or agreed to in writing, shall any Contributor be
      liable to You for damages, including any direct, indirect, special,
      incidental, or consequential damages of any character arising as a
      result of this License or out of the use or inability to use the
      Work (including but not limited to damages for loss of goodwill,
      work stoppage, computer failure or malfunction, or any and all
      other commercial damages or losses), even if such Contributor
      has been advised of the possibility of such damages.

   9. Accepting Warranty or Additional Liability. While redistributing
      the Work or Derivative Works thereof, You may choose to offer,
      and charge a fee for, acceptance of support, warranty, indemnity,
      or other liability obligations and/or rights consistent with this
      License. However, in accepting such obligations, You may act only
      on Your own behalf and on Your sole responsibility, not on behalf
      of any other Contributor, and only if You agree to indemnify,
      defend, and hold each Contributor harmless for any liability
      incurred by, or claims asserted against, such Contributor by reason
      of your accepting any such warranty or additional liability.

   END OF TERMS AND CONDITIONS

   APPENDIX: How to apply the Apache License to your work.

      To apply the Apache License to your work, attach the following
      boilerplate notice, with the fields enclosed by brackets "[]"
      replaced with your own identifying information. (Don't include
      the brackets!)  The text should be enclosed in the appropriate
      comment syntax for the file format. We also recommend that a
      file or class name and description of purpose be included on the
      same "printed page" as the copyright notice for easier
      identification within third-party archives.

   Copyright [yyyy] [name of copyright owner]

   Licensed under the Apache License, Version 2.0 (the "License");
   you may not use this file except in compliance with the License.
   You may obtain a copy of the License at

       http://www.apache.org/licenses/LICENSE-2.0

   Unless required by applicable law or agreed to in writing, software
   distributed under the License is distributed on an "AS IS" BASIS,
   WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   See the License for the specific language governing permissions and
   limitations under the License.
"""#
}
