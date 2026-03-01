//
//  ContentView.swift
//  MyClock
//
//  Created by Hiro Ikezawa on 2023/01/11.
//

import SwiftUI
import UIKit

let DARKTEXTCOLOR = Color(red: 0, green: 0, blue: 20)
let DARKBACKCOLOR = Color(red: 0, green: 0, blue: 0.3)
let BACKGROUNDCOLOR = Color.black

// MARK: - Document
class MyClockDoc: ObservableObject {
    @Published var timeText = ""
    @Published var timeTextH = ""
    @Published var timeTextM = ""
    @Published var dateText = ""
    @Published var textColor = Color.blue

    private var grad_green: Double = 0.0
    private var grad_red: Double = 0.0
    @Published var gradColor = Color(red: 0, green: 0, blue: 0.3)
    @Published var neon_rad: CGFloat = 0
    @Published var blGradSameColor: Bool = false
    @Published var blChangeOnTap: Bool = false
    private var colorChangeElapseSec: Float = 0.0

    @Published var blRandomColor: Bool = false
    @Published var blRandomColorH: Bool = false

    private let dateFormatter = DateFormatter()

    func loadDefaults() {
        UserDefaults.standard.register(defaults: [
            "neon_rad" : 10.0,
            "blRandomColor" : true,
            "blRandomColorH" : false,
            "blGradSameColor" : true,
            "blChangeOnTap" : true
        ])

        textColor = Color(
            .sRGB,
            red: UserDefaults.standard.double(forKey: "textColorR"),
            green: UserDefaults.standard.double(forKey: "textColorG"),
            blue: UserDefaults.standard.double(forKey: "textColorB"),
            opacity: 1.0
        )

        gradColor = Color(
            .sRGB,
            red: UserDefaults.standard.double(forKey: "gradColorR"),
            green: UserDefaults.standard.double(forKey: "gradColorG"),
            blue: UserDefaults.standard.double(forKey: "gradColorB"),
            opacity: 1.0
        )

        if textColor == .black && gradColor == .black {
            gradColor = Color(red: 0.3, green: 0, blue: 0.10 )
            textColor = .red
        }

        neon_rad = CGFloat(UserDefaults.standard.float(forKey: "neon_rad"))

        blRandomColor = UserDefaults.standard.bool(forKey: "blRandomColor")
        blRandomColorH = UserDefaults.standard.bool(forKey: "blRandomColorH")
        blGradSameColor = UserDefaults.standard.bool(forKey: "blGradSameColor")
        blChangeOnTap = UserDefaults.standard.bool(forKey: "blChangeOnTap")
    }

    func saveDefaults() {
        print("save")
        UserDefaults.standard.set(true, forKey: "saved")

        let color = textColor
        if let components = color.cgColor?.components {
            UserDefaults.standard.set(components[0], forKey: "textColorR")
            UserDefaults.standard.set(components[1], forKey: "textColorG")
            UserDefaults.standard.set(components[2], forKey: "textColorB")
        }

        let gcolor = gradColor
        if let components = gcolor.cgColor?.components {
            UserDefaults.standard.set(components[0], forKey: "gradColorR")
            UserDefaults.standard.set(components[1], forKey: "gradColorG")
            UserDefaults.standard.set(components[2], forKey: "gradColorB")
        }

        UserDefaults.standard.set(neon_rad, forKey: "neon_rad")

        UserDefaults.standard.set(blRandomColor, forKey: "blRandomColor")
        UserDefaults.standard.set(blRandomColorH, forKey: "blRandomColorH")
        UserDefaults.standard.set(blGradSameColor, forKey: "blGradSameColor")
        UserDefaults.standard.set(blChangeOnTap, forKey: "blChangeOnTap")
    }

    func changeColorRandom() {
        while true {
            let r = Int.random(in: 1...2) == 1 ? 0.0 : CGFloat.random(in: 0...0.5) + 0.5
            let g = Int.random(in: 1...2) == 1 ? 0.0 : CGFloat.random(in: 0...0.5) + 0.5
            let b = Int.random(in: 1...2) == 1 ? 0.0 : CGFloat.random(in: 0...0.5) + 0.5
            textColor = Color(red: r, green: g, blue: b )
            if blGradSameColor {
                gradColor = Color(red: r / 2, green: g / 2, blue: b / 2 )
            }
            if textColor != .black { break }
        }
        // 背景色（別色の場合）
        if !blGradSameColor {
            while true {
                let r = Int.random(in: 1...2) == 1 ? 0.0 : CGFloat.random(in: 0...0.5)
                let g = Int.random(in: 1...2) == 1 ? 0.0 : CGFloat.random(in: 0...0.5)
                let b = Int.random(in: 1...2) == 1 ? 0.0 : CGFloat.random(in: 0...0.5)
                gradColor = Color(red: r, green: g, blue: b )
                if gradColor != .black { break }
            }
        }
    }

    @objc private func interval_func() {
        let now = Date()
        let lhour = Calendar.current.component(.hour, from: now)
        let lminute = Calendar.current.component(.minute, from: now)

        // Random Color Change
        if blRandomColor {
            colorChangeElapseSec += 0.5
            if colorChangeElapseSec >= 60 {
                colorChangeElapseSec = 0
                changeColorRandom()
            }
        } else if blRandomColorH {
            colorChangeElapseSec += 0.5
            if colorChangeElapseSec >= 60 * 60 {
                colorChangeElapseSec = 0
                changeColorRandom()
            }
        }

        timeTextH = String(format: "%2d", lhour)
        timeTextM = String(format: "%02d", lminute)

        dateText = dateFormatter.string(from: Date())
    }

    init() {
        loadDefaults()

        dateFormatter.dateFormat = "MM/dd(E)"
        dateFormatter.locale = Locale(identifier: "ja_jp")

        // Set up timer to fire every 0.5 sec
        let newTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            self.interval_func()
        }
        newTimer.tolerance = 0.2
        RunLoop.current.add(newTimer, forMode: .common)
    }
}

// MARK: - RootView
struct RootView: View {
    @ObservedObject var myClockDoc = MyClockDoc()

    @State var disappearNum: Int = 0
    @State var selection: Int = 1

    var body: some View {
        TabView(selection: $selection) {
            ForEach(1..<3, id: \.self) { i in
                ContentView(num: i,
                            disappearNum: $disappearNum,
                            myClockDoc: myClockDoc)
                .tag(i)
            }
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        // ★ 白帯対策：アプリ全体で黒を全面に敷く
        .background(Color.black.ignoresSafeArea())
        .onChange(of: selection) { _ in
            print("\(selection)ページ目に移行している途中です")
        }
        .onChange(of: disappearNum) { _ in
            print("\(selection)ページ目です")
        }
        // ステータスバーを隠す（全体で一括）
        .statusBar(hidden: true)
    }
}

// MARK: - ContentView
struct ContentView: View {
    let num: Int
    @Binding var disappearNum: Int
    @ObservedObject var myClockDoc: MyClockDoc

    var body: some View {
        let boundsize: CGRect = UIScreen.main.bounds
        let w = Int(boundsize.width)
        let fontsize: CGFloat = CGFloat(Double(w) / 3.3)

        ZStack {
            // ★ 画面全体を塗るグラデーション（SafeArea含む）
            LinearGradient(
                gradient: Gradient(colors: [.black, myClockDoc.gradColor]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .onTapGesture {
                if myClockDoc.blChangeOnTap {
                    myClockDoc.changeColorRandom()
                }
            }

            if num == 1 {
                HStack(alignment: .center) {
                    Text(myClockDoc.timeTextH)
                        .font(.custom("Noteworthy", size: fontsize))
                        .foregroundColor(myClockDoc.textColor)
                        .shadow(color: myClockDoc.textColor, radius: 5 + myClockDoc.neon_rad)
                        .shadow(color: myClockDoc.textColor, radius: 5 + myClockDoc.neon_rad)
                        .shadow(color: myClockDoc.textColor.opacity(0.8), radius: 1 + myClockDoc.neon_rad)

                    Text(":")
                        .font(.custom("Noteworthy", size: fontsize))
                        .foregroundColor(myClockDoc.textColor)
                        .shadow(color: myClockDoc.textColor, radius: 5 + myClockDoc.neon_rad)
                        .shadow(color: myClockDoc.textColor, radius: 5 + myClockDoc.neon_rad)
                        .shadow(color: myClockDoc.textColor.opacity(0.8), radius: 1 + myClockDoc.neon_rad)

                    Text(myClockDoc.timeTextM)
                        .font(.custom("Noteworthy", size: fontsize))
                        .foregroundColor(myClockDoc.textColor)
                        .shadow(color: myClockDoc.textColor, radius: 5 + myClockDoc.neon_rad)
                        .shadow(color: myClockDoc.textColor, radius: 5 + myClockDoc.neon_rad)
                        .shadow(color: myClockDoc.textColor.opacity(0.8), radius: 1 + myClockDoc.neon_rad)
                }
                .onAppear {
                    // 画面ロックをしない
                    UIApplication.shared.isIdleTimerDisabled = true
                }
                .onDisappear {
                    // 所定の時間がたつと画面ロックする
                    UIApplication.shared.isIdleTimerDisabled = false
                }
            }

            if num == 2 {
                VStack {
                    ColorPicker("背景色の選択", selection: $myClockDoc.gradColor)
                    ColorPicker("文字色の選択", selection: $myClockDoc.textColor)
                    Toggle("背景のタップで色変更", isOn: $myClockDoc.blChangeOnTap)

                    VStack {
                        Toggle("1分おきにランダム", isOn: $myClockDoc.blRandomColor)
                            .allowsHitTesting(!myClockDoc.blRandomColorH)
                            .opacity(!(myClockDoc.blRandomColorH && !myClockDoc.blRandomColor) ? 1 : 0.2)

                        Toggle("1時間おきにランダム", isOn: $myClockDoc.blRandomColorH)
                            .allowsHitTesting(!myClockDoc.blRandomColor)
                            .opacity(!(!myClockDoc.blRandomColorH && myClockDoc.blRandomColor) ? 1 : 0.2)

                        Toggle("背景同系色", isOn: $myClockDoc.blGradSameColor)
                    }
                }
                .font(.custom("Noteworthy", size: 15))
                .foregroundColor(.white)
                .onDisappear {
                    myClockDoc.saveDefaults()
                }
                .frame(width: CGFloat(w) * 0.5)
            }
        }
        // 余計な枠線・aspectRatio・重複した ignoresSafeArea/statusBarHidden は削除済み
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        RootView()
            .previewDevice("iPhone 12")
    }
}
