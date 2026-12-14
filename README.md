# Каталог экспонатов Института искусств в Чикаго

Учебное кроссплатформенное приложение на Flutter.

ЛР-3 «Сеть»: моки из ЛР-2 заменены реальными данными из [Art Institute of Chicago API](https://api.artic.edu/docs/).
Список с поиском и бесконечной пагинацией, деталь со связанными работами (приходят вторым запросом),
обработка ошибок с кнопкой «Повторить», светлая и тёмная тема, русский и английский интерфейс.

## Запуск проекта

### 1. Клонирование репозитория и установка зависимостей:
```bash
git clone https://github.com/PolinaSedikova/chicago_art_catalog.git
cd chicago_art_catalog
flutter pub get
```

### 2. Запуск в браузере (Таргет 1):
```bash
flutter run -d chrome
```

### 3. Запуск на Windows Desktop (Таргет 2):
```bash
flutter run -d windows
```

### 4. Запуск на Android (Таргет 3):
```bash
flutter run -d android
```

## Сеть вместо моков (ЛР-3)

Цепочка обязательна: **API-клиент → датасорс → репозиторий → Cubit или Bloc → экран.**

| Слой / файл | Что делает |
|---|---|
| `lib/common/network/dio_client.dart` | Создаёт `Dio` один раз: базовый адрес `https://api.artic.edu/api/v1`, таймауты 10/20 с, `LogInterceptor` только в debug |
| `lib/common/network/load_exception.dart` | `sealed class LoadException`: нет сети, таймаут, 404, ошибка сервера, некорректный ответ |
| `lib/common/widgets/load_error_view.dart` | Единый виджет ошибки: сообщение из ARB и кнопка «Повторить» |
| `lib/features/artwork/data/dto/` | `ArtworkDto`, `ArtworkResponseDto`, `ArtworkSearchResponseDto` на `json_serializable` (`checked: true`) вместе с `*.g.dart` |
| `lib/features/artwork/data/api/artwork_api.dart` | `ArtworkApi`: один метод на один адрес сервера, возвращает DTO |
| `lib/features/artwork/data/data_sources/` | `IArtworkDataSource` и `NetworkArtworkDataSource`: вызывают API, ловят `DioException` и бросают `LoadException` |
| `lib/features/artwork/data/mappers/artwork_mapper.dart` | `ArtworkDtoMapper`: перевод DTO в доменную модель `ArtworkModel` |
| `lib/features/artwork/data/artwork_repository.dart` | `ArtworkRepository`: DTO → модели, пагинация, деталь вместе со связанными работами |
| `lib/features/artwork/presentation/bloc/list/` | `ArtworkListCubit`: загрузка, поиск с дебаунсом 400 мс, `loadMore`, состояния загрузки/ошибки |
| `lib/features/artwork/presentation/bloc/detail/` | `ArtworkDetailBloc`: события `Opened/Retried`, состояния `Loading/Loaded/NotFound/Failure` |
| `lib/app.dart` | Сборка всей цепочки зависимостей в корне приложения |

### Запросы к Art Institute of Chicago API

| Экран / действие | Адрес и параметры | Описание |
|---|---|---|
| Список (страница) | `GET /artworks/search?query[exists][field]=image_id&fields=…&limit=10&page=N` | Постраничная выдача работ, у которых есть изображение |
| Поиск | `GET /artworks/search?query[bool][must][0][multi_match][query]=…&query[bool][must][0][multi_match][fields][0]=title&query[bool][must][0][multi_match][fields][1]=artist_title&query[bool][must][1][exists][field]=image_id&limit=10&page=N` | Полнотекстовый поиск по названию и автору; пустой результат — «Ничего не найдено» |
| Деталь | `GET /artworks/{id}?fields=…` | Карточка экспоната; на неизвестный id сервер отдаёт 404 |
| Связанные | `GET /artworks/search?query[term][artist_id]={artistId}&fields=…&limit=6` | Другие работы того же автора; ответ уже содержит все поля, поэтому отдельные запросы за каждой работой не нужны |

Итого на открытие детали — **два запроса** (запись + работы автора), на страницу списка — один.

Особенности источника, заложенные в код:

- **только GET.** POST на `/artworks/search` работает, но браузер шлёт preflight `OPTIONS`, а сервер отвечает 405 — на web запрос упадёт по CORS; поэтому фильтры передаются bracket-нотацией в GET;
- **web и `Referer`.** API отвечает 403 на запросы с `Referer` вида `http://localhost:...`, поэтому в `web/index.html` включена политика `no-referrer` — иначе приложение на dev-сервере не грузит данные вообще;
- **картинки.** AIC отдаёт изображения только с `Referer` на `artic.edu`, поэтому на io-таргетах заголовок передаётся явно, а на web показывается буква-заглушка (браузерный Referer либо localhost, либо отключён);
- **пагинация постраничная** (`page` с 1 + `limit`), репозиторий переводит `offset → page`;
- **дедупликация по `id`** при добавлении страницы, иначе при сдвиге выдачи появляются повторы;
- у поиска без фильтра сервер отдаёт неверный `total`, поэтому `hasMore` считается как «пришло ровно `limit` записей».

### Генерация DTO

`*.g.dart` лежат в репозитории. После правок DTO:
```bash
dart run build_runner build --delete-conflicting-outputs
```

### Известные ограничения

- **На web из `localhost` не загружаются картинки.** AIC отдаёт изображения только при «непустом» `Referer` не с локальной машины, а в браузере Referer один на всю страницу. На `localhost`/`127.0.0.1` он отключён (иначе API отвечает 403 и данные не приходят), поэтому вместо миниатюр показывается буква-заглушка. На Windows и Android заголовок передаётся явно, на реальном домене работает политика браузера по умолчанию. Чтобы увидеть картинки в web, отдайте сборку с любого не-localhost хоста.
- **API закрыт Cloudflare.** При частых запросах подряд сервер может ответить 403 (managed challenge). Приложение показывает это как экран ошибки с кнопкой «Повторить»; через несколько минут доступ возвращается.

## Скриншоты

### ЛР-3 — данные из сети

| | |
|---|---|
| ![Список, светлая тема](screenshots/lab3_list_light.png) | ![Список, тёмная тема](screenshots/lab3_list_dark.png) |
| ![Список, русский язык](screenshots/lab3_list_ru.png) | ![Поиск по сети](screenshots/lab3_search_ru.png) |
| ![Ничего не найдено](screenshots/lab3_empty_ru.png) | ![Ошибка с кнопкой «Повторить»](screenshots/lab3_error.png) |
| ![Деталь](screenshots/lab3_detail.png) | ![Полноэкранный просмотр](screenshots/lab3_fullscreen.png) |
| ![Android: список](screenshots/lab3_android_list.png) | ![Android: деталь](screenshots/lab3_android_detail.png) |

### ЛР-2 — моки

![alt text](screenshots/list_narrow.png)
![alt text](screenshots/list_wide_black.png)
![alt text](screenshots/list_wide_nothing_found.png)
![alt text](screenshots/list_wide_rus.png)
![alt text](screenshots/list_wide.png)
![alt text](screenshots/detail_narrow.png)
![alt text](screenshots/detail_wide.png)
