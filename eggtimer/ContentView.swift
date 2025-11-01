import SwiftUI

struct ContentView: View {
    @State private var selectedOption = 1 // 1 = S, 2 = M, 3 = L
    @State private var sliderValue: Double = 0.0
    @State private var remainingTime: Int? = nil
    @State private var timerActive = false
    @State private var timer: Timer? = nil

    var body: some View {
        VStack(spacing: 24) {
            
            Text("EGGSYNC")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(Color.pink.opacity(0.3))
                        .blur(radius: 2)
                )
                .shadow(radius: 4)
                .padding(.top, 30)


            Spacer()

            HStack(spacing: 30) {
                ForEach(1...3, id: \.self) { index in
                    Button(action: {
                        selectedOption = index
                    }) {
                        Image("icon\(index)")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 90, height: 90)
                            .padding(8)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(selectedOption == index ? Color.white : Color.clear, lineWidth: 3)
                            )
                            .opacity(selectedOption == index ? 1.0 : 0.6)
                            .animation(.easeInOut(duration: 0.2), value: selectedOption)
                    }
                }
            }

            VStack(spacing: 15) {
                ZStack {
                    GeometryReader { geo in
                        let w = geo.size.width
                        let circleSize: CGFloat = 30

                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.3))
                            .frame(height: 20)
                            .position(x: w/2, y: 10)

                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white)
                            .frame(width: max(0, w * sliderValue), height: 20)
                            .position(x: (w * sliderValue) / 2, y: 10)

                        Circle()
                            .fill(Color.white)
                            .frame(width: circleSize, height: circleSize)
                            .position(x: min(max(circleSize/2, w * sliderValue), w - circleSize/2), y: 10)
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        let newValue = min(max(0, value.location.x / w), 1)
                                        sliderValue = newValue
                                    }
                            )
                            .shadow(radius: 4)
                    }
                    .frame(height: 20)
                    .padding(.horizontal, 40)
                }

                HStack {
                    ForEach(["Az Pişmiş", "Orta", "Tam Pişmiş"], id: \.self) { label in
                        Text(label)
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(
                                label == currentCookText(for: sliderValue)
                                ? .white
                                : Color.white.opacity(0.4)
                            )
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 40)
                .animation(.easeInOut(duration: 0.2), value: sliderValue)
            }

            VStack(spacing: 15) {
                if let remaining = remainingTime {
                    Text("Kalan Süre: \(formatTime(remaining))")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                } else {
                    
                }

                Button(action: {
                    if timerActive {
                        stopTimer()
                    } else {
                        startTimer()
                    }
                }) {
                    Text(timerActive ? "Durdur" : "Pişirmeye Başla")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.pink)
                        .padding(.vertical, 14)
                        .padding(.horizontal, 50)
                        .background(Color.white)
                        .cornerRadius(15)
                        .shadow(radius: 5)
                }
            }
            .padding(.bottom, 120)

            Spacer()
        }
        .background(
            Image("background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        )
    }

    func currentCookText(for value: Double) -> String {
        switch value {
        case 0..<0.33: return "Az Pişmiş"
        case 0.33..<0.66: return "Orta"
        default: return "Tam Pişmiş"
        }
    }

    func cookingTime() -> Int {
        var baseTime: Int
        switch selectedOption {
        case 1: baseTime = 180
        case 2: baseTime = 300
        default: baseTime = 420
        }

        switch currentCookText(for: sliderValue) {
        case "Az Pişmiş": return baseTime
        case "Orta": return baseTime + 60
        default: return baseTime + 120
        }
    }

    func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    func startTimer() {
        remainingTime = cookingTime()
        timerActive = true
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if let remaining = remainingTime, remaining > 0 {
                remainingTime = remaining - 1
            } else {
                stopTimer()
            }
        }
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
        timerActive = false
        remainingTime = nil
    }
}
