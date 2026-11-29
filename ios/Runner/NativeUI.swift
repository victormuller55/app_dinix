import Flutter
import UIKit

enum NativeUI {
  static let channelName = "app_dinix/native_ui"

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      DispatchQueue.main.async {
        switch call.method {
        case "showConfirm":
          guard let args = call.arguments as? [String: Any] else {
            result(FlutterError(code: "bad_args", message: "Argumentos inválidos", details: nil))
            return
          }
          showConfirm(args: args, result: result)
        case "showActionSheet":
          guard let args = call.arguments as? [String: Any] else {
            result(FlutterError(code: "bad_args", message: "Argumentos inválidos", details: nil))
            return
          }
          showActionSheet(args: args, result: result)
        case "showDatePicker":
          guard let args = call.arguments as? [String: Any] else {
            result(FlutterError(code: "bad_args", message: "Argumentos inválidos", details: nil))
            return
          }
          showDatePicker(args: args, result: result)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  private static func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let window = scenes
      .flatMap { $0.windows }
      .first(where: \.isKeyWindow) ?? scenes.first?.windows.first
    var top = window?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }

  private static func showConfirm(args: [String: Any], result: @escaping FlutterResult) {
    guard let host = topViewController() else {
      result(FlutterError(code: "no_vc", message: "Nenhuma tela disponível", details: nil))
      return
    }

    let title = args["title"] as? String
    let message = args["message"] as? String
    let confirmLabel = args["confirmLabel"] as? String ?? "OK"
    let cancelLabel = args["cancelLabel"] as? String ?? "Cancelar"
    let destructive = args["destructive"] as? Bool ?? false

    let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: cancelLabel, style: .cancel) { _ in
      result(false)
    })
    alert.addAction(UIAlertAction(
      title: confirmLabel,
      style: destructive ? .destructive : .default
    ) { _ in
      result(true)
    })
    host.present(alert, animated: true)
  }

  private static func showActionSheet(args: [String: Any], result: @escaping FlutterResult) {
    guard let host = topViewController() else {
      result(FlutterError(code: "no_vc", message: "Nenhuma tela disponível", details: nil))
      return
    }

    let title = args["title"] as? String
    let message = args["message"] as? String
    let cancelLabel = args["cancelLabel"] as? String ?? "Cancelar"
    let actions = args["actions"] as? [[String: Any]] ?? []

    let sheet = UIAlertController(title: title, message: message, preferredStyle: .actionSheet)
    for action in actions {
      let id = action["id"] as? String ?? ""
      let label = action["title"] as? String ?? id
      let destructive = action["destructive"] as? Bool ?? false
      sheet.addAction(UIAlertAction(
        title: label,
        style: destructive ? .destructive : .default
      ) { _ in
        result(id)
      })
    }
    sheet.addAction(UIAlertAction(title: cancelLabel, style: .cancel) { _ in
      result(nil)
    })

    if let popover = sheet.popoverPresentationController {
      popover.sourceView = host.view
      popover.sourceRect = CGRect(
        x: host.view.bounds.midX,
        y: host.view.bounds.midY,
        width: 0,
        height: 0
      )
      popover.permittedArrowDirections = []
    }

    host.present(sheet, animated: true)
  }

  private static func showDatePicker(args: [String: Any], result: @escaping FlutterResult) {
    guard let host = topViewController() else {
      result(FlutterError(code: "no_vc", message: "Nenhuma tela disponível", details: nil))
      return
    }

    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.dateFormat = "yyyy-MM-dd"

    guard
      let initial = (args["initial"] as? String).flatMap(formatter.date(from:)),
      let first = (args["first"] as? String).flatMap(formatter.date(from:)),
      let last = (args["last"] as? String).flatMap(formatter.date(from:))
    else {
      result(FlutterError(code: "bad_args", message: "Datas inválidas", details: nil))
      return
    }

    let picker = NativeDatePickerController(
      initial: initial,
      first: first,
      last: last,
      title: args["title"] as? String,
      onFinish: { date in
        result(date.map(formatter.string(from:)))
      }
    )
    let navigation = UINavigationController(rootViewController: picker)
    navigation.overrideUserInterfaceStyle = (args["dark"] as? Bool ?? false) ? .dark : .light
    navigation.presentationController?.delegate = picker
    if let sheet = navigation.sheetPresentationController {
      sheet.detents = [.large()]
    }
    host.present(navigation, animated: true)
  }
}

/// Calendário do sistema com Cancelar e OK na barra superior.
private final class NativeDatePickerController: UIViewController,
  UIAdaptivePresentationControllerDelegate {
  private let picker = UIDatePicker()
  private let onFinish: (Date?) -> Void
  private var finished = false

  init(
    initial: Date,
    first: Date,
    last: Date,
    title: String?,
    onFinish: @escaping (Date?) -> Void
  ) {
    self.onFinish = onFinish
    super.init(nibName: nil, bundle: nil)
    self.title = title
    picker.datePickerMode = .date
    picker.preferredDatePickerStyle = .inline
    picker.minimumDate = first
    picker.maximumDate = last
    picker.date = initial
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) não é usado")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .systemBackground
    navigationItem.leftBarButtonItem = UIBarButtonItem(
      barButtonSystemItem: .cancel,
      target: self,
      action: #selector(cancel)
    )
    navigationItem.rightBarButtonItem = UIBarButtonItem(
      barButtonSystemItem: .done,
      target: self,
      action: #selector(confirm)
    )

    picker.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(picker)
    NSLayoutConstraint.activate([
      picker.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
      picker.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
      picker.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
    ])
  }

  @objc private func cancel() {
    finish(with: nil)
    dismiss(animated: true)
  }

  @objc private func confirm() {
    finish(with: picker.date)
    dismiss(animated: true)
  }

  /// Fechar arrastando a folha para baixo conta como cancelar.
  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    finish(with: nil)
  }

  private func finish(with date: Date?) {
    guard !finished else { return }
    finished = true
    onFinish(date)
  }
}
