//
//  ViewController.swift
//  ColorRandomizerApp
//
//  Created by Ерош Айтжанов on 08.12.2025.
//

import UIKit
import SnapKit

struct RandomColor: Decodable {
    let rgb: RGB
    
    struct RGB: Decodable {
        let r: Int
        let g: Int
        let b: Int
    }
}

class ViewController: UIViewController {

    private let colorView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        view.backgroundColor = .systemGray4
        return view
    }()

    private let button: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Generate Gradient", for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 18, weight: .medium)
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        button.addTarget(self, action: #selector(generateGradient), for: .touchUpInside)
    }

    private func setupUI() {
        view.backgroundColor = .white
        view.addSubview(colorView)
        view.addSubview(button)

        colorView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(250)
        }

        button.snp.makeConstraints { make in
            make.top.equalTo(colorView.snp.bottom).offset(32)
            make.centerX.equalToSuperview()
        }
    }

    @objc private func generateGradient() {
        fetchThreeColors { [weak self] colors in
            guard colors.count == 3 else { return }
            self?.applyGradient(colors)
        }
    }

    // ❗ TASK FOR YOU
    func fetchThreeColors(completion: @escaping ([UIColor]) -> Void) {
        let api = "https://www.thecolorapi.com/random?format=json" // try with postman and create model file
        
        // Use above api to make 3 random colors.
        // TODO: Implement with DispatchGroup

       guard let url = URL(string: api) else {
            completion([])
            return
        }

        let group = DispatchGroup()
        var colors: [UIColor] = []

        for _ in 0..<3 {
            group.enter()

            URLSession.shared.dataTask(with: url) { data, _, error in
                defer { group.leave() }

                guard error == nil, let data = data else { return }

                do {
                    let randomColor = try JSONDecoder().decode(RandomColor.self, from: data)
                    let r = CGFloat(randomColor.rgb.r) / 255.0
                    let g = CGFloat(randomColor.rgb.g) / 255.0
                    let b = CGFloat(randomColor.rgb.b) / 255.0
                    let color = UIColor(red: r, green: g, blue: b, alpha: 1)

                    DispatchQueue.main.async {
                        colors.append(color)
                    }
                } catch {
                    print("Decoding error: \(error)")
                }
            }.resume()
        }

        group.notify(queue: .main) {
            completion(colors)
        }
  
       // completion([.red, .blue, .green]) // just example
        // You can use colors using hex number or rgb or other ways
    }

    func applyGradient(_ colors: [UIColor]) {
        let gradient = CAGradientLayer()
        gradient.frame = colorView.bounds
        gradient.colors = colors.map { $0.cgColor }
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)

        colorView.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        colorView.layer.insertSublayer(gradient, at: 0)
    }
}
