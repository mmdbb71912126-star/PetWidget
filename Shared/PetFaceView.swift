//
//  PetFaceView.swift
//  PetWidget
//
//  纯 Canvas 画的宠物脸，不依赖任何图片资源。按 expression 切换眼睛 / 嘴巴 / 装饰。
//  App 与 Widget 共用。
//

import SwiftUI

struct PetFaceView: View {

    var expression: PetExpression
    var motion: PetMotion = .idle

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let center = CGPoint(x: w / 2, y: h * 0.56)
            let faceR = min(w, h) * 0.34

            // 耳朵
            var leftEar = Path()
            leftEar.move(to: CGPoint(x: center.x - faceR * 0.78, y: center.y - faceR * 0.52))
            leftEar.addLine(to: CGPoint(x: center.x - faceR * 0.95, y: center.y - faceR * 1.25))
            leftEar.addLine(to: CGPoint(x: center.x - faceR * 0.18, y: center.y - faceR * 0.86))
            leftEar.closeSubpath()

            var rightEar = Path()
            rightEar.move(to: CGPoint(x: center.x + faceR * 0.78, y: center.y - faceR * 0.52))
            rightEar.addLine(to: CGPoint(x: center.x + faceR * 0.95, y: center.y - faceR * 1.25))
            rightEar.addLine(to: CGPoint(x: center.x + faceR * 0.18, y: center.y - faceR * 0.86))
            rightEar.closeSubpath()

            let furTop = Color(red: 0.98, green: 0.84, blue: 0.72)
            let furBottom = Color(red: 0.93, green: 0.66, blue: 0.52)

            context.fill(leftEar, with: .color(furBottom))
            context.fill(rightEar, with: .color(furBottom))

            // 脸
            let faceRect = CGRect(x: center.x - faceR, y: center.y - faceR, width: faceR * 2, height: faceR * 2)
            let face = Path(ellipseIn: faceRect)
            context.fill(face, with: .linearGradient(
                Gradient(colors: [furTop, furBottom]),
                startPoint: CGPoint(x: center.x, y: center.y - faceR),
                endPoint: CGPoint(x: center.x, y: center.y + faceR)
            ))

            // 腮红
            let blushR = faceR * 0.20
            var blushPath = Path()
            blushPath.addEllipse(in: CGRect(x: center.x - faceR * 0.72 - blushR, y: center.y + faceR * 0.10, width: blushR * 2, height: blushR * 1.5))
            blushPath.addEllipse(in: CGRect(x: center.x + faceR * 0.72 - blushR, y: center.y + faceR * 0.10, width: blushR * 2, height: blushR * 1.5))
            context.fill(blushPath, with: .color(Color.pink.opacity(0.28)))

            drawEyes(&context, expression: expression, center: center, faceR: faceR)
            drawMouth(&context, expression: expression, center: center, faceR: faceR)
            drawDecorations(&context, expression: expression, motion: motion, center: center, faceR: faceR)
        }
    }

    private func drawEyes(_ context: inout GraphicsContext,
                          expression: PetExpression,
                          center: CGPoint,
                          faceR: CGFloat) {
        let eyeY = center.y - faceR * 0.18
        let eyeDx = faceR * 0.40
        let eyeR = faceR * 0.13
        let ink = Color(red: 0.22, green: 0.16, blue: 0.14)

        switch expression {
        case .loved:
            for sign in [CGFloat(-1), 1] {
                let x = center.x + sign * eyeDx
                var heart = Path()
                heart.move(to: CGPoint(x: x, y: eyeY + eyeR * 0.9))
                heart.addCurve(to: CGPoint(x: x - eyeR, y: eyeY - eyeR * 0.2),
                               control1: CGPoint(x: x - eyeR * 0.9, y: eyeY + eyeR * 0.2),
                               control2: CGPoint(x: x - eyeR, y: eyeY + eyeR * 0.3))
                heart.addCurve(to: CGPoint(x: x, y: eyeY - eyeR * 0.9),
                               control1: CGPoint(x: x - eyeR * 0.9, y: eyeY - eyeR * 1.0),
                               control2: CGPoint(x: x - eyeR * 0.4, y: eyeY - eyeR * 1.1))
                heart.addCurve(to: CGPoint(x: x + eyeR, y: eyeY - eyeR * 0.2),
                               control1: CGPoint(x: x + eyeR * 0.4, y: eyeY - eyeR * 1.1),
                               control2: CGPoint(x: x + eyeR * 0.9, y: eyeY - eyeR * 1.0))
                heart.addCurve(to: CGPoint(x: x, y: eyeY + eyeR * 0.9),
                               control1: CGPoint(x: x + eyeR, y: eyeY + eyeR * 0.3),
                               control2: CGPoint(x: x + eyeR * 0.9, y: eyeY + eyeR * 0.2))
                context.fill(heart, with: .color(Color.pink.opacity(0.9)))
            }

        case .sleepy:
            for sign in [CGFloat(-1), 1] {
                let x = center.x + sign * eyeDx
                var arc = Path()
                arc.move(to: CGPoint(x: x - eyeR, y: eyeY))
                arc.addQuadCurve(to: CGPoint(x: x + eyeR, y: eyeY),
                                 control: CGPoint(x: x, y: eyeY + eyeR * 0.9))
                context.stroke(arc, with: .color(ink), style: StrokeStyle(lineWidth: max(1.5, faceR * 0.06), lineCap: .round))
            }

        case .happy, .excited:
            for sign in [CGFloat(-1), 1] {
                let x = center.x + sign * eyeDx
                var arc = Path()
                arc.move(to: CGPoint(x: x - eyeR, y: eyeY + eyeR * 0.4))
                arc.addQuadCurve(to: CGPoint(x: x + eyeR, y: eyeY + eyeR * 0.4),
                                 control: CGPoint(x: x, y: eyeY - eyeR * 0.8))
                context.stroke(arc, with: .color(ink), style: StrokeStyle(lineWidth: max(1.5, faceR * 0.06), lineCap: .round))
            }

        case .sad:
            for sign in [CGFloat(-1), 1] {
                let x = center.x + sign * eyeDx
                context.fill(Path(ellipseIn: CGRect(x: x - eyeR * 0.7, y: eyeY - eyeR * 0.7, width: eyeR * 1.4, height: eyeR * 1.4)),
                             with: .color(ink))
                var brow = Path()
                brow.move(to: CGPoint(x: x - sign * eyeR * 1.1, y: eyeY - eyeR * 1.3))
                brow.addLine(to: CGPoint(x: x + sign * eyeR * 1.1, y: eyeY - eyeR * 1.9))
                context.stroke(brow, with: .color(ink), style: StrokeStyle(lineWidth: max(1.2, faceR * 0.05), lineCap: .round))
            }

        default:
            for sign in [CGFloat(-1), 1] {
                let x = center.x + sign * eyeDx
                context.fill(Path(ellipseIn: CGRect(x: x - eyeR * 0.8, y: eyeY - eyeR * 0.9, width: eyeR * 1.6, height: eyeR * 1.9)),
                             with: .color(ink))
                context.fill(Path(ellipseIn: CGRect(x: x - eyeR * 0.2, y: eyeY - eyeR * 0.6, width: eyeR * 0.5, height: eyeR * 0.5)),
                             with: .color(Color.white.opacity(0.85)))
            }
        }
    }

    private func drawMouth(_ context: inout GraphicsContext,
                           expression: PetExpression,
                           center: CGPoint,
                           faceR: CGFloat) {
        let mouthY = center.y + faceR * 0.30
        let ink = Color(red: 0.30, green: 0.18, blue: 0.16)
        let lineWidth = max(1.5, faceR * 0.055)

        switch expression {
        case .hungry:
            var open = Path()
            open.addEllipse(in: CGRect(x: center.x - faceR * 0.18, y: mouthY - faceR * 0.05,
                                       width: faceR * 0.36, height: faceR * 0.30))
            context.fill(open, with: .color(Color(red: 0.55, green: 0.20, blue: 0.22)))
            context.fill(Path(ellipseIn: CGRect(x: center.x - faceR * 0.12, y: mouthY + faceR * 0.13,
                                                width: faceR * 0.24, height: faceR * 0.10)),
                         with: .color(Color.pink.opacity(0.75)))

        case .sad:
            var arc = Path()
            arc.move(to: CGPoint(x: center.x - faceR * 0.16, y: mouthY + faceR * 0.08))
            arc.addQuadCurve(to: CGPoint(x: center.x + faceR * 0.16, y: mouthY + faceR * 0.08),
                             control: CGPoint(x: center.x, y: mouthY - faceR * 0.10))
            context.stroke(arc, with: .color(ink), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))

        case .happy, .excited, .loved:
            var smile = Path()
            smile.move(to: CGPoint(x: center.x - faceR * 0.22, y: mouthY - faceR * 0.04))
            smile.addQuadCurve(to: CGPoint(x: center.x + faceR * 0.22, y: mouthY - faceR * 0.04),
                               control: CGPoint(x: center.x, y: mouthY + faceR * 0.16))
            context.stroke(smile, with: .color(ink), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))

        case .sleepy:
            var small = Path()
            small.addEllipse(in: CGRect(x: center.x - faceR * 0.08, y: mouthY - faceR * 0.02,
                                        width: faceR * 0.16, height: faceR * 0.12))
            context.fill(small, with: .color(ink.opacity(0.7)))

        default:
            var line = Path()
            line.move(to: CGPoint(x: center.x - faceR * 0.10, y: mouthY))
            line.addLine(to: CGPoint(x: center.x + faceR * 0.10, y: mouthY))
            context.stroke(line, with: .color(ink), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        }
    }

    private func drawDecorations(_ context: inout GraphicsContext,
                                 expression: PetExpression,
                                 motion: PetMotion,
                                 center: CGPoint,
                                 faceR: CGFloat) {
        if expression == .excited {
            for (dx, dy, scale) in [(-1.05, -0.55, 1.0), (1.05, -0.45, 0.8), (0.95, 0.35, 0.6)] as [(CGFloat, CGFloat, CGFloat)] {
                let p = CGPoint(x: center.x + dx * faceR, y: center.y + dy * faceR)
                let s = faceR * 0.10 * scale
                var star = Path()
                star.move(to: CGPoint(x: p.x, y: p.y - s * 2))
                star.addQuadCurve(to: CGPoint(x: p.x + s * 2, y: p.y), control: CGPoint(x: p.x + s * 0.4, y: p.y - s * 0.4))
                star.addQuadCurve(to: CGPoint(x: p.x, y: p.y + s * 2), control: CGPoint(x: p.x + s * 0.4, y: p.y + s * 0.4))
                star.addQuadCurve(to: CGPoint(x: p.x - s * 2, y: p.y), control: CGPoint(x: p.x - s * 0.4, y: p.y + s * 0.4))
                star.addQuadCurve(to: CGPoint(x: p.x, y: p.y - s * 2), control: CGPoint(x: p.x - s * 0.4, y: p.y - s * 0.4))
                context.fill(star, with: .color(Color.yellow.opacity(0.85)))
            }
        }

        if expression == .sleepy || motion == .sleeping {
            let zs: [(CGFloat, CGFloat, CGFloat)] = [(0.9, 0.2, 1.0), (1.15, 0.02, 0.7), (1.4, -0.16, 0.5)]
            for (dx, dy, scale) in zs {
                let p = CGPoint(x: center.x + dx * faceR, y: center.y + dy * faceR)
                let text = Text("Z")
                    .font(.system(size: max(8, faceR * 0.20 * scale), weight: .bold))
                    .foregroundColor(Color.white.opacity(0.75))
                context.draw(text, at: p)
            }
        }
    }
}

#Preview {
    HStack(spacing: 8) {
        PetFaceView(expression: .normal)
        PetFaceView(expression: .happy)
        PetFaceView(expression: .excited)
        PetFaceView(expression: .hungry)
        PetFaceView(expression: .sleepy)
        PetFaceView(expression: .sad)
        PetFaceView(expression: .loved)
    }
    .frame(width: 660, height: 120)
    .background(Color(red: 0.10, green: 0.10, blue: 0.14))
}
