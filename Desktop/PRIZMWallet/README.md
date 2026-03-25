# PRIZM Wallet — iOS / iPadOS

<p align="center">
  <img src="PRIZMWallet/Resources/Assets.xcassets/AppIcon.appiconset/icon_1024.png" width="120" alt="PRIZM Wallet"/>
</p>

<p align="center">
  <strong>Открытый некастодиальный кошелёк PRIZM для iPhone и iPad</strong><br>
  Open-source, non-custodial PRIZM blockchain wallet for iOS & iPadOS
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-16.0%2B-purple?style=flat-square&logo=apple"/>
  <img src="https://img.shields.io/badge/iPadOS-16.0%2B-purple?style=flat-square&logo=apple"/>
  <img src="https://img.shields.io/badge/Swift-5.9-orange?style=flat-square&logo=swift"/>
  <img src="https://img.shields.io/badge/SwiftUI-4.0-blue?style=flat-square"/>
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square"/>
  <img src="https://img.shields.io/badge/PRIZM-API%209976-blueviolet?style=flat-square"/>
</p>

---

## Возможности

| Функция | Описание |
|---|---|
| 🔐 **Полный доступ** | Вход по парольной фразе, AES-256-GCM шифрование в Keychain |
| 👁 **Наблюдатель** | Только адрес — просмотр баланса и истории без ключей |
| 📷 **QR-совместимость** | Полная совместимость с PRIZM Android (генерация и сканирование) |
| 💸 **Отправка PZM** | Автоматический расчёт комиссии 0.5%, поддержка сообщений |
| ⭐ **Парамайнинг** | Расчёт дохода в реальном времени с учётом реферальной сети |
| 🌐 **Автопоиск нод** | Параллельное сканирование 6+ публичных нод PRIZM |
| 🔒 **Face ID / Touch ID** | Биометрическая защита через LocalAuthentication |
| 📱 **iPhone + iPad** | Адаптивный интерфейс для обоих форматов |

---

## Скриншоты

> _Добавьте скриншоты после сборки в папку `/Screenshots`_

---

## Требования

- **Xcode** 15.0 или новее
- **macOS** 13.5 (Ventura) или новее
- **iOS/iPadOS** 16.0+ на целевом устройстве
- Apple Developer Account (для установки на реальное устройство)

---

## Установка и сборка

### 1. Клонировать репозиторий
```bash
git clone https://github.com/prizmspace/prizm-wallet-ios.git
cd prizm-wallet-ios
```

### 2. Открыть в Xcode
```bash
open PRIZMWallet.xcodeproj
```

### 3. Добавить иконку приложения
Поместите файл `logoprizmmain.png` в:
```
PRIZMWallet/Resources/Assets.xcassets/AppIcon.appiconset/
```

### 4. Настроить подпись (Signing)
В Xcode:
- Выберите таргет **PRIZMWallet**
- Вкладка **Signing & Capabilities**
- Установите ваш **Team** (Apple Developer Account)
- Bundle ID: `org.prizm.wallet` (или измените на свой)

### 5. Собрать и запустить
```
Product → Run  (⌘R)
```

### Установка на устройство без App Store
- **TestFlight** — через App Store Connect (рекомендуется)
- **AltStore** — бесплатно, без Developer Account, до 3 приложений
- **Sideloadly** — бесплатно для личных устройств
- **Ad Hoc / Enterprise** — для корпоративного распространения

---

## Архитектура проекта

```
PRIZMWallet/
├── PRIZMWalletApp.swift          # @main, AppState, DI
├── ContentView.swift             # RootView, MainTabView, Toast
│
├── Sources/
│   ├── Models/
│   │   ├── WalletModel.swift     # Wallet, PRIZMQRPayload, CreateWalletInput
│   │   └── TransactionModel.swift # PRIZMTransaction, API response models
│   │
│   ├── Services/
│   │   ├── KeychainService.swift  # AES-256-GCM + iOS Keychain
│   │   ├── NodeService.swift      # Автопоиск нод, health-check
│   │   ├── PRIZMAPIService.swift  # Полный PRIZM API клиент
│   │   └── QRService.swift        # Генерация QR (CoreImage) + AVFoundation сканер
│   │
│   ├── ViewModels/
│   │   └── WalletViewModel.swift  # @MainActor, бизнес-логика
│   │
│   ├── Views/
│   │   ├── SplashView.swift       # Анимированный сплеш + инициализация нод
│   │   ├── AuthView.swift         # Вход по фразе / по адресу
│   │   ├── WalletListView.swift   # Список кошельков с балансами
│   │   ├── WalletDetailView.swift # Детали: баланс, парамайнинг, транзакции
│   │   ├── SendView.swift         # Отправка PZM с цифровой клавиатурой
│   │   ├── ReceiveView.swift      # QR-код для получения
│   │   ├── ScanQRView.swift       # AVFoundation QR сканер
│   │   ├── TransactionDetailView.swift
│   │   ├── SettingsView.swift
│   │   └── NodeScannerView.swift
│   │
│   └── Utilities/
│       ├── Theme.swift            # Дизайн-система: цвета, шрифты, стили
│       └── Extensions.swift       # String/Double/View extensions
│
├── Resources/
│   └── Assets.xcassets/
│
└── Info.plist
```

### Паттерн: MVVM + Services

```
View → ViewModel (@MainActor) → Service → PRIZM Node API
         ↓
      Keychain (секреты, AES-256-GCM)
```

---

## Безопасность

### Хранение секретных фраз

```swift
// KeychainService.swift
// 1. Генерируется мастер-ключ AES-256 и сохраняется в Keychain
let masterKey = SymmetricKey(size: .bits256)

// 2. Парольная фраза шифруется AES-256-GCM
let sealed = try AES.GCM.seal(phraseData, using: masterKey)

// 3. Зашифрованные данные — в Keychain с флагом:
kSecAttrAccessibleWhenUnlockedThisDeviceOnly
// → данные недоступны когда устройство заблокировано
// → данные НЕ копируются в iCloud
// → данные привязаны к конкретному устройству
```

### Что никогда не происходит
- ❌ Парольная фраза не передаётся на сервер в открытом виде (только при `sendMoney` — POST запрос напрямую к ноде)
- ❌ Секреты не хранятся в `UserDefaults`
- ❌ Нет аналитики, трекеров, рекламы
- ❌ Нет централизованного сервера — только прямое подключение к нодам PRIZM

---

## QR-совместимость с PRIZM Android

### Формат QR-кода

```
PRIZM-TGBP-4W3V-PFRY-4P9DC
0f90850362da81cc292b3ec6ad933cf55f71760f009d93cd58224ed4d238ae51
[100.00]  ← опционально, сумма
```

**Строка 1** — RS-адрес (начинается с `PRIZM-`)  
**Строка 2** — публичный ключ (64 hex символа)  
**Строка 3** — запрашиваемая сумма в PZM (опционально)

Этот формат полностью совместим с официальным PRIZM Android приложением в обе стороны.

### Парсинг (Swift)
```swift
// WalletModel.swift — PRIZMQRPayload
init(rawString: String) {
    let lines = rawString.trimmingCharacters(in: .whitespacesAndNewlines)
        .components(separatedBy: .newlines)
    for line in lines {
        if line.hasPrefix("PRIZM-") && line.count >= 20 { address = line }
        else if line.count == 64 && line.allSatisfy({ $0.isHexDigit }) { publicKey = line }
        else if let amt = Double(line), amt > 0 { amount = amt }
    }
}
```

---

## PRIZM API

Используются следующие эндпоинты (порт 9976):

| №    | requestType                   | Описание                        |
|------|-------------------------------|---------------------------------|
| 5.2  | `getAccount`                  | Информация об аккаунте          |
| 5.6  | `getAccountId`                | ID из парольной фразы (POST)    |
| 5.11 | `getAccountPublicKey`         | Публичный ключ                  |
| 5.14 | `getBalance`                  | Баланс аккаунта                 |
| 5.15 | `getBlockchainTransactions`   | История транзакций              |
| 5.16 | `getGuaranteedBalance`        | Гарантированный баланс          |
| 5.20 | `sendMoney`                   | Отправка PZM (POST)             |
| 17.3 | `getBlockchainStatus`         | Статус блокчейна / health-check |
| 17.7 | `getTime`                     | Текущее время сети              |
| 23.8 | `rsConvert`                   | Конвертация адреса              |

### Важные константы

```swift
// 1 PRIZM = 100 NQT  (Not a Quanta Token — внутренняя единица)
// Комиссия: 0.5% от суммы, мин 0.05 PZM, макс 10.00 PZM
// Genesis block timestamp: 2017-05-10 = Unix 1494374400
// API порт: 9976
```

---

## Публичные ноды PRIZM

| Хост | Порт | Приоритет |
|---|---|---|
| node1.prizm.space | 9976 | 1 (основная) |
| node2.prizm.space | 9976 | 2 |
| node3.prizm.space | 9976 | 3 |
| node4.prizm.space | 9976 | 4 |
| node5.prizm.space | 9976 | 5 |
| api.prizm.space   | 9976 | 6 |

Приложение автоматически выбирает наиболее актуальную ноду при запуске и переключается при недоступности.

---

## Участие в разработке (Contributing)

1. Fork репозитория
2. Создайте ветку: `git checkout -b feature/my-feature`
3. Commit: `git commit -m 'Add: my feature'`
4. Push: `git push origin feature/my-feature`
5. Откройте Pull Request

### Roadmap

- [ ] Генерация новых кошельков (создание парольной фразы)
- [ ] Поддержка нескольких языков (EN/RU)
- [ ] Push-уведомления о входящих транзакциях
- [ ] Виджет для главного экрана (WidgetKit)
- [ ] Экспорт CSV истории транзакций
- [ ] iPad split-view layout
- [ ] Поддержка HTTPS нод

---

## Лицензия

MIT License — см. [LICENSE](LICENSE)

---

## Ссылки

- 🌐 [prizm.space](https://prizm.space) — официальный сайт PRIZM
- 📖 [PRIZM API Docs](http://localhost:9976/test) — документация API (при запущенной ноде)
- 📱 PRIZM Android Wallet — официальное Android приложение

---

<p align="center">Made with ❤️ for the PRIZM community</p>
