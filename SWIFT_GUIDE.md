# 🐆 Ирбис ЕНТ — Swift/SwiftUI
## Полная инструкция: от нуля до App Store

---

## Оглавление

1. [Создать Xcode-проект](#1-создать-xcode-проект)
2. [Добавить все файлы](#2-добавить-все-файлы)
3. [Добавить зависимости (AdMob)](#3-добавить-admob)
4. [Настроить Info.plist](#4-настроить-infoplist)
5. [Настроить In-App Purchases в App Store Connect](#5-настроить-iap)
6. [Запустить на симуляторе](#6-запустить-на-симуляторе)
7. [Настроить AdMob](#7-настроить-admob)
8. [Сборка и App Store](#8-сборка-и-app-store)
9. [Быстрые команды](#9-быстрые-команды)

---

## 1. Создать Xcode-проект

### 1.1 Открыть Xcode и создать проект

1. Открой **Xcode** → **Create New Project**
2. Выбери **iOS → App**
3. Заполни:
   - **Product Name**: `IrbisENT`
   - **Team**: выбери свой Apple Developer аккаунт
   - **Organization Identifier**: `kz.irbis`
   - **Bundle Identifier**: станет `kz.irbis.IrbisENT` — **измени на `kz.irbis.app`** (см. ниже)
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Use Core Data**: ❌ не нужно
   - **Include Tests**: ❌ не нужно
4. Нажми **Next** → выбери папку → **Create**

### 1.2 Изменить Bundle Identifier

1. В левой панели кликни на **IrbisENT** (синяя иконка)
2. Вкладка **Signing & Capabilities**
3. В поле **Bundle Identifier** введи: `kz.irbis.app`
4. В поле **Team** — выбери свой аккаунт

### 1.3 Установить минимальную версию iOS

1. Вкладка **General**
2. **Minimum Deployments**: iOS **16.0**
   (нужно для Charts framework и StoreKit 2)

---

## 2. Добавить все файлы

### 2.1 Удалить стандартные файлы Xcode

Xcode создаёт `ContentView.swift` и `IrbisENTApp.swift` по умолчанию.
Наши файлы заменяют их — удали оригиналы:
- Правой кнопкой → **Delete** → **Move to Trash**

### 2.2 Создать структуру папок

В Xcode, в левой панели (Navigator):
- Правая кнопка на папке **IrbisENT** → **New Group**
- Создай группы:
  ```
  IrbisENT/
  ├── Config/
  ├── Models/
  ├── Services/
  ├── Views/
  │   ├── Auth/
  │   ├── Home/
  │   ├── Map/
  │   ├── Quiz/
  │   ├── Stats/
  │   ├── Profile/
  │   ├── Simulator/
  │   └── Components/
  ├── Utils/
  └── Resources/
  ```

### 2.3 Добавить файлы из архива

Для каждого `.swift` файла:
1. Правая кнопка на нужной группе → **Add Files to "IrbisENT"**
2. Выбери файл(ы) → убедись что стоит галочка **Copy items if needed**
3. **Add**

**Список файлов и куда класть:**

| Файл | Группа |
|---|---|
| `AppConfig.swift`         | Config/ |
| `Colors.swift`            | Utils/ |
| `Question.swift`          | Models/ |
| `UserProfile.swift`       | Models/ |
| `SupabaseService.swift`   | Services/ |
| `QuestionsService.swift`  | Services/ |
| `GameStore.swift`         | Services/ |
| `StoreKitService.swift`   | Services/ |
| `AdMobService.swift`      | Services/ |
| `IrbisENTApp.swift`       | IrbisENT/ (корень) |
| `ContentView.swift`       | IrbisENT/ (корень) |
| `MascotView.swift`        | Views/Components/ |
| `PaywallView.swift`       | Views/Components/ |
| `AuthView.swift`          | Views/Auth/ |
| `HomeView.swift`          | Views/Home/ |
| `MapView.swift`           | Views/Map/ |
| `QuizView.swift`          | Views/Quiz/ |
| `KnowledgeCardView.swift` | Views/Quiz/ |
| `StatsView.swift`         | Views/Stats/ |
| `ProfileView.swift`       | Views/Profile/ |
| `SimulatorView.swift`     | Views/Simulator/ |

### 2.4 Добавить questions.json

1. Правая кнопка на **Resources/** → **Add Files**
2. Выбери `questions.json`
3. ✅ **Copy items if needed** — галочка должна быть
4. В **Add to targets** — убедись что стоит галочка **IrbisENT**

---

## 3. Добавить AdMob

### 3.1 Добавить Google Mobile Ads через SPM

1. В Xcode: меню **File → Add Package Dependencies**
2. В поле поиска вставь:
   ```
   https://github.com/googleads/swift-package-manager-google-mobile-ads
   ```
3. Нажми **Add Package**
4. Выбери **GoogleMobileAds** → **Add Package**

### 3.2 Зарегистрироваться в AdMob

1. Открой **https://admob.google.com**
2. Войди с Google аккаунтом
3. **Добавить приложение** → iOS → введи название `Ирбис ЕНТ`
4. Получишь **App ID** вида `ca-app-pub-XXXXXXXXXX~XXXXXXXXXX`
5. Создай рекламные блоки:
   - **Banner** → скопируй Ad Unit ID
   - **Interstitial** → скопируй Ad Unit ID
6. Вставь все три ID в `AppConfig.swift`:
   ```swift
   static let admobAppID          = "ca-app-pub-XXXXXXXXXX~XXXXXXXXXX"
   static let admobBannerID       = "ca-app-pub-XXXXXXXXXX/XXXXXXXXXX"
   static let admobInterstitialID = "ca-app-pub-XXXXXXXXXX/XXXXXXXXXX"
   ```

> ⚠️ **Пока не зарегистрировался в AdMob** — в `AppConfig.swift` уже стоят
> тестовые ID Google. Реклама будет показываться (тестовая).
> Замени на настоящие ID после одобрения аккаунта AdMob.

---

## 4. Настроить Info.plist

### 4.1 Добавить AdMob App ID

1. В Xcode: кликни на **IrbisENT** → вкладка **Info**
2. Нажми **+** в конце списка → добавь ключ:
   - Key: `GADApplicationIdentifier`
   - Type: String
   - Value: твой AdMob App ID (`ca-app-pub-XXX~XXX`)

### 4.2 Добавить URL Scheme для Google OAuth

1. На той же вкладке **Info** → найди **URL Types** (или создай)
2. Нажми **+** → заполни:
   - **URL Schemes**: `kz.irbis.app`
   - **Identifier**: `kz.irbis.app`

### 4.3 Добавить разрешение на HTTPS запросы

Добавь ключ `NSAppTransportSecurity`:
```
NSAppTransportSecurity → Dictionary
  NSAllowsArbitraryLoads → Boolean → NO
```

---

## 5. Настроить IAP

### 5.1 Создать продукты в App Store Connect

1. Открой **https://appstoreconnect.apple.com**
2. Твоё приложение → **Monetization → In-App Purchases**
3. Нажми **+** → **Auto-Renewable Subscription**
4. Создай группу: `Ирбис Premium`
5. Создай 3 продукта:

| Product ID | Название | Цена |
|---|---|---|
| `kz.irbis.premium.monthly`   | Ирбис Premium — 1 месяц  | 2 990 ₸ (Tier 3 KZT) |
| `kz.irbis.premium.quarterly` | Ирбис Premium — 3 месяца | 5 990 ₸ (Tier 6 KZT) |
| `kz.irbis.premium.yearly`    | Ирбис Premium — 1 год    | 15 990 ₸ (Tier 16 KZT) |

6. Для каждого заполни:
   - **Reference Name**: `Monthly Premium` / `Quarterly` / `Yearly`
   - **Product ID**: как указано выше
   - **Price**: выбери ближайший Tier для Казахстана

### 5.2 Добавить StoreKit конфигурацию для тестирования

Чтобы тестировать IAP в симуляторе **без реальных денег**:

1. Xcode → **File → New → File**
2. Выбери **StoreKit Configuration File** → назови `Products`
3. Нажми **+** → **Add Auto-Renewable Subscription**
4. Добавь все 3 продукта с теми же Product ID

5. Схему для тестирования: **Product → Scheme → Edit Scheme**
   → **Run** → вкладка **Options**
   → **StoreKit Configuration**: выбери `Products.storekit`

---

## 6. Запустить на симуляторе

```
Cmd+R  →  приложение запускается в симуляторе
```

**Если ошибки компиляции:**

1. **"Cannot find type 'GADBannerView'"** — AdMob SDK не добавлен (шаг 3.1)
2. **"Module 'Charts' not found"** — убедись что iOS 16+ в настройках
3. **"Missing required module 'StoreKit'"** — добавь StoreKit в Frameworks:
   Target → General → Frameworks → **+** → `StoreKit.framework`

---

## 7. Настройки Supabase для iOS

### 7.1 Добавить Deep Link redirect

В Supabase → **Authentication → URL Configuration**:
- **Redirect URLs** добавь: `kz.irbis.app://`

### 7.2 Убедись что "Confirm email" выключен

Authentication → Providers → Email → **Confirm email = OFF**

---

## 8. Сборка и App Store

### 8.1 Подготовить иконку

Нужна одна иконка **1024×1024 px** (PNG, без прозрачности):

1. Создай на **canva.com** (1024×1024, индиго фон, 🐆 снежный барс)
2. В Xcode: **Assets.xcassets → AppIcon**
3. Перетащи иконку в слот **1024pt** (App Store)
4. Для остальных размеров — сайт **appicon.co** (загружаешь 1024px, получаешь все размеры)

### 8.2 Archive и загрузка

1. **Product → Destination → Any iOS Device (arm64)**
2. **Product → Archive** (Cmd+Shift+B → Archive)
3. Ждёшь ~5-10 минут
4. Откроется **Organizer**
5. **Distribute App → App Store Connect → Upload**
6. Следуй шагам → Upload

### 8.3 TestFlight

1. App Store Connect → **TestFlight** → ждёшь ~30 минут обработки
2. Создай группу тестировщиков → добавь свой Apple ID
3. iPhone: скачай **TestFlight** → приложение появится

### 8.4 Submit for Review

App Store Connect → твоё приложение:
- Скриншоты: минимум 3 для iPhone 6.7"
- Описание на русском
- Privacy Policy URL (обязательно!)
- Демо аккаунт для ревью
- **Submit**

---

## 9. Быстрые команды

| Действие | Shortcut |
|---|---|
| Запустить на симуляторе | `Cmd + R` |
| Остановить | `Cmd + .` |
| Собрать (без запуска) | `Cmd + B` |
| Archive для App Store | `Product → Archive` |
| Clean Build Folder | `Cmd + Shift + K` |
| Preview в Canvas | `Cmd + Option + Return` |
| Симулятор: скриншот | `Cmd + S` |
| Открыть консоль | `Cmd + Shift + C` |

---

## Структура файлов (итог)

```
IrbisENT/
├── IrbisENTApp.swift          ← Точка входа + инициализация сервисов
├── ContentView.swift          ← Tab bar навигация
├── Config/
│   └── AppConfig.swift        ← Все ключи и константы (СУДА ВСТАВЛЯЙ КЛЮЧИ)
├── Models/
│   ├── Question.swift         ← Модели данных (Subject, Topic, Question)
│   └── UserProfile.swift      ← User, GameStateRecord
├── Services/
│   ├── SupabaseService.swift  ← Авторизация + сохранение прогресса
│   ├── QuestionsService.swift ← Загрузка вопросов (JSON + Google Sheets)
│   ├── GameStore.swift        ← XP, жизни, стрик, прогресс (главный стор)
│   ├── StoreKitService.swift  ← Apple In-App Purchases
│   └── AdMobService.swift     ← Реклама баннер + интерстишиал
├── Utils/
│   └── Colors.swift           ← Цвета, градиенты, .neuCard() модификатор
├── Views/
│   ├── Auth/
│   │   └── AuthView.swift     ← Вход / регистрация по логину
│   ├── Home/
│   │   └── HomeView.swift     ← Главная: прогноз, предметы, быстрые действия
│   ├── Map/
│   │   └── MapView.swift      ← Карта предметов и тем
│   ├── Quiz/
│   │   ├── QuizView.swift     ← Квиз: вопросы, жизни, прогресс
│   │   └── KnowledgeCardView.swift ← Всплывающее объяснение ошибки
│   ├── Stats/
│   │   └── StatsView.swift    ← Аналитика, уровни, калькулятор грантов
│   ├── Profile/
│   │   └── ProfileView.swift  ← Профиль, достижения, архив ошибок
│   ├── Simulator/
│   │   └── SimulatorView.swift ← Симулятор ЕНТ (Premium)
│   └── Components/
│       ├── MascotView.swift   ← Алан снежный барс с эмоциями
│       └── PaywallView.swift  ← Экран покупки Premium (StoreKit 2)
└── Resources/
    └── questions.json         ← Резервные вопросы (бандл приложения)
```

---

## Как работает монетизация

```
Пользователь нажимает на Premium функцию
              ↓
         PaywallView
              ↓
    StoreKitService.purchase()
              ↓
    Apple обрабатывает платёж
              ↓
   SubscriptionService.checkStatus()
              ↓
      isPremium = true
              ↓
   Функция разблокирована
   Реклама скрыта
```

**Apple берёт комиссию:** 30% первый год, 15% после года подписки.
Тебе приходит 70-85% от цены подписки.

---

*Ирбис ЕНТ · Swift/SwiftUI · Казахстан 🇰🇿*
