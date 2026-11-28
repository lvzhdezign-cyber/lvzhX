# lvzhX — сборка и установка без Mac

## Что внутри
- `Sources/` — весь Swift-код (включая `lvzhXApp.swift` — точку входа, без неё проект не запустится)
- `Assets.xcassets/` — иконка приложения
- `project.yml` — описание проекта для **XcodeGen** (сам генерирует `.xcodeproj`, руками собирать не нужно)
- `codemagic.yaml` — конфиг для облачной сборки на Codemagic

## Шаг 1 — залить на GitHub
1. Зайди на github.com → New repository → назови `lvzhX`
2. Загрузи всю эту папку целиком (кнопка "uploading an existing file" в вебе — Git не нужен)

## Шаг 2 — собрать на Codemagic
1. Зарегистрируйся на codemagic.io (бесплатный тариф хватит)
2. Add application → выбери свой репозиторий `lvzhX`
3. Codemagic сам подхватит `codemagic.yaml` из корня
4. Start new build → workflow `lvzhX Unsigned Build`
5. После сборки (5-10 минут) скачай артефакт `lvzhX-unsigned.ipa`

## Шаг 3 — поставить на iPhone через Sideloadly (Windows)
1. Скачай Sideloadly: sideloadly.io (есть версия под Windows)
2. Подключи iPhone по кабелю, разреши компьютеру доверие
3. Перетащи `lvzhX-unsigned.ipa` в Sideloadly
4. Введи свой обычный Apple ID (бесплатный, без Developer Program)
5. Sideloadly сам подпишет и установит

⚠️ С бесплатным Apple ID приложение будет работать 7 дней, потом нужно переустановить тем же способом (повторно через Sideloadly, пересборка не нужна — тот же .ipa).

На устройстве после установки: Настройки → Основные → VPN и управление устройством → довериться профилю разработчика.
