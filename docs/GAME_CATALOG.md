# DEADONION — полный игровой каталог

> Справочник сверяется с `scripts/main.gd` и `scripts/inventory.gd` ветки `main`. Условия ниже отражают текущую реализацию исходников. Если точка получения не найдена, это прямо отмечено, а не заменено догадкой.

**Обновлено:** 27 декабря 2026  
**Проверенная версия исходников на момент подготовки:** `main`  
**Реестр предметов:** 41 записей · **Комнаты:** 22 · **Спутники:** 5 · **Враждебные вида:** 3 · **Боссы:** 6

## Визуальный и экранный стандарт

- Ориентация Android: горизонтальная Landscape.
- Логический кадр: 640×360, пропорция 16:9.
- Пиксельная фильтрация: nearest-neighbour; детализация окружения и объектов должна соответствовать стилю персонажей.
- Художественное направление: детализированный dark-fantasy Pixel Art с разными палитрами материалов для камня, корней, стекла, пепла и звёздных залов.

## 1. Предметы и реликвии

Сумка ограничена шестью ячейками. Экипировка имеет три слота: charm, focus, cloak. Пассивный бонус скорости суммируется по экипированным предметам с общим пределом +35%. Активные способности доступны только у соответствующих экипируемых реликвий.

| ID в сохранении | Название | Тип | Эффект из реестра | Как получить / условие |
|---|---|---|---|---|
| `ashglass_heart` | **Ashglass Heart** | амулет | Rare victory relic: steadies the bearer against hostile strikes. | В текущем `main.gd` не найдено активного подбора или наградного триггера; предмет присутствует в реестре данных. |
| `thornbound_sigil` | **Thornbound Sigil** | фокус | Rare victory relic: sharpens the timing of active relic casts. | В текущем `main.gd` не найдено активного подбора или наградного триггера; предмет присутствует в реестре данных. |
| `wraithveil_cloak` | **Wraithveil Cloak** | плащ | Rare victory relic: grants a brief veil-step after an ability. | В текущем `main.gd` не найдено активного подбора или наградного триггера; предмет присутствует в реестре данных. |
| `verdant_heart` | **Verdant Heart** | амулет | Arena victory relic: its quiet pulse strengthens the bearer. | Победа над THE ROOT-CROWNED (комната 15); награда ожидает получения у печати арены, если сумка заполнена. |
| `prism_of_silence` | **Prism of Silence** | фокус | Arena victory relic: a shard of the Abbess’s reflected memory. | Победа над THE MIRROR ABBESS (комната 16); награда ожидает получения у печати арены, если сумка заполнена. |
| `eclipse_mantle` | **Eclipse Mantle** | плащ | Arena victory relic: a mantle woven from the edge of the eclipse. | Победа над THE ECLIPSE SERAPH (комната 17); награда ожидает получения у печати арены, если сумка заполнена. |
| `root_crown_essence` | **Crownroot Essence** | амулет | Equipped passive: +10% movement speed; shares the charm slot. | Безупречная победа над THE ROOT-CROWNED; отдельная награда арены. |
| `abbess_reflection` | **The Abbess’s True Reflection** | фокус | Equipped passive: +8% movement speed; shares the focus slot. | Безупречная победа над THE MIRROR ABBESS; отдельная награда арены. |
| `seraph_starheart` | **Seraph Starheart** | плащ | Equipped passive: +15% movement speed; shares the cloak slot. | Безупречная победа над THE ECLIPSE SERAPH; отдельная награда арены. |
| `crownroot_tear` | **Crownroot Tear** | амулет | Rare post-arena relic: a quiet pulse strengthens the bearer after a flawless strike. | Завершить рунное испытание комнаты 18: ЛЕВО → ЦЕНТР → ПРАВО; затем взаимодействовать с центральной печатью. |
| `abbess_mirrorheart` | **Abbess Mirrorheart** | фокус | Rare post-arena relic: reveals a brief glimmer after a successful dodge. | Завершить рунное испытание комнаты 19: ПРАВО → ЛЕВО → ЦЕНТР; затем взаимодействовать с центральной печатью. |
| `seraph_choir_ember` | **Seraph Choir Ember** | плащ | Rare post-arena relic: leaves a short veil of starlight after an ability. | Завершить рунное испытание комнаты 20: ЦЕНТР → ПРАВО → ЛЕВО; затем взаимодействовать с центральной печатью. |
| `crownroot_warden` | **Crownroot Warden** | амулет | Secret boss relic: +12% movement speed. | Победить CROWNROOT WARDEN в комнате 18. |
| `glass_choir_matron` | **Glass Choir Matron** | фокус | Secret boss relic: +12% movement speed. | Победить GLASS CHOIR MATRON в комнате 19. |
| `nullstar_archon` | **Nullstar Archon** | плащ | Secret boss relic: +12% movement speed. | Победить NULLSTAR ARCHON в комнате 20. |
| `triune_coda` | **Triune Coda** | фокус | Exclusive gallery reward: +12% movement speed and a permanent record of the three secret endings. | Победить всех трёх секретных боссов; награда открывается автоматически при регистрации всех трёх их концовок. |
| `threefold_seal` | **Threefold Seal** | амулет | Exclusive gallery reward: +10% movement speed; its mark opens the fourth page. | Победить всех трёх секретных боссов; выдаётся вместе с Triune Coda. |
| `unwritten_star` | **Unwritten Star** | плащ | Fourth ending keepsake: +18% movement speed. | Открыть четвёртую страницу после трёх секретных концовок и полностью пересмотреть сцену THE UNWRITTEN STAR. |
| `witness_lantern` | **Witness Lantern** | фокус | Final chamber keepsake: +12% movement speed when equipped. | Завершить три испытания в The Unwritten Throne и полностью пересмотреть финальную сцену THE FIRST WITNESS. |
| `sealed_relic` | **Sealed Relic** | фокус | Passive: +8% movement. Active: Seal Unbound reveals inscriptions. | Подбор в The Hollow Sanctum (комната 0). |
| `ash_coin` | **Ashen Coin** | амулет | Passive: +5% movement. Active: Coinsong marks hidden treasure. | Подбор в The Hollow Sanctum (комната 0). |
| `moon_shard` | **Moon Shard** | фокус | Passive: +8% movement. Active: Moon Echo outlines creatures. | Подбор в The Rootbound Vestibule (комната 1). |
| `root_key` | **Rootbound Key** | сюжетный предмет | Reveals the sealed passage. | Подбор в The Rootbound Vestibule (комната 1); открывает проход в Veiled Reliquary. |
| `old_charm` | **Old Charm** | амулет | Passive: +5% movement. Active: Quiet Ward reveals runes. | Подбор в The Rootbound Vestibule (комната 1). |
| `ember_locket` | **Ember Locket** | амулет | Passive: +15% movement. Active: Ember Heart grants a speed surge. | Содержимое сундука Sanctum Cache в The Hollow Sanctum. |
| `dusk_focus` | **Dusk Focus** | фокус | Passive: +8% movement. Active: Dusk Map outlines creature paths. | Содержимое сундука Root Cache в The Rootbound Vestibule. |
| `rootweave_cloak` | **Rootweave Mantle** | плащ | Passive: +15% movement. Active: Mothstep grants a swift passage. | Содержимое сундука Reliquary Cache в The Veiled Reliquary. |
| `dewglass_seed` | **Dewglass Seed** | сюжетный предмет | Secret keepsake: its light records the Root Hollow's quiet growth. | Подбор в Silent Conservatory после открытия скрытой оранжереи и проявления Silent Bloom. |
| `echo_thimble` | **Echo Thimble** | сюжетный предмет | Secret keepsake: it preserves a fragment of the Hush Moth's song. | Подбор в Silent Conservatory после открытия скрытой оранжереи и проявления Silent Bloom. |
| `rootheart_lantern` | **Rootheart Lantern** | сюжетный предмет | Secret keepsake: its glow remembers paths through living stone. | После совместного испытания Root Ward + Echo Chime в Root Hollow. |
| `mothsong_spindle` | **Mothsong Spindle** | сюжетный предмет | Secret keepsake: it holds the Hush Moth's hidden lullaby. | После совместного испытания Root Ward + Echo Chime в Root Hollow. |
| `silver_fern_heart` | **Silver Fern Heart** | сюжетный предмет | Secret keepsake: it preserves the final chord of the Conservatory. | После загадки Glass Leaf Memory в Root Hollow. |
| `hush_bell_fragment` | **Hush Bell Fragment** | сюжетный предмет | Secret keepsake: it remembers the companions' joined call. | После загадки Glass Leaf Memory в Root Hollow. |
| `fivefold_seed` | **Fivefold Seed** | сюжетный предмет | Secret keepsake: it carries the shared rhythm of five trusted presences. | После Fivefold Concordance в Root Hollow. |
| `concordance_compass` | **Concordance Compass** | сюжетный предмет | Secret keepsake: it remembers the path made by companions acting together. | После Fivefold Concordance в Root Hollow. |
| `starroot_lens` | **Starroot Lens** | сюжетный предмет | Secret keepsake: it reveals the quiet geometry of the Rootbound Observatory. | После резонанса трёх столпов в Rootbound Observatory: ЛЕВО → ПРАВО → ЦЕНТР. |
| `nightroot_crown` | **Nightroot Crown** | сюжетный предмет | Secret keepsake: it remembers the five companions’ vigil. | После Concordance Pulse пяти доверенных спутников, в First Dawn Vault. |
| `first_dawn_seed` | **First Dawn Seed** | сюжетный предмет | Secret keepsake: it carries the opening note of the final theme. | После Concordance Pulse пяти доверенных спутников, в First Dawn Vault. |
| `last_star_fragment` | **Last Star Fragment** | сюжетный предмет | Secret keepsake: it completes the First Dawn Vault’s memory chord. | После последовательности камней памяти в First Dawn Vault: ЦЕНТР → ЛЕВО → ПРАВО. |
| `keeper_thread` | **Keeper Thread** | сюжетный предмет | Secret keepsake: it binds the five companion seals into one memory. | После Fivefold Trial Rootkeeper в The Keeper’s Wake. |
| `dawn_remnant` | **Dawn Remnant** | сюжетный предмет | Secret keepsake: proof that the first journey reached its ending. | После записи первой концовки в The Unwritten Room. |

### Активные способности экипируемых реликвий

| Предмет | Активная способность | Действие |
|---|---|---|
| Ember Locket | Ember Heart | Кратковременный рывок скорости. |
| Ashen Coin | Coinsong | Помечает ближайшие скрытые сокровища. |
| Old Charm | Quiet Ward | Проявляет слабые руны. |
| Sealed Relic | Seal Unbound | Проявляет надписи. |
| Moon Shard | Moon Echo | Подсвечивает ближайших существ. |
| Dusk Focus | Dusk Map | Показывает следы существ. |
| Rootweave Mantle | Mothstep | Кратковременное ускорение/быстрый проход. |

**Важно о каталоге:** три предмета Ashglass Heart, Thornbound Sigil и Wraithveil Cloak есть в реестре `ITEMS`, но для них не найден действующий путь выдачи в текущем `main.gd`. Они перечислены, чтобы не потерять данные, но пока не считаются гарантированно доступными в прохождении.

## 2. Существа и спутники

Пять дружелюбных существ создаются в начале игры и сохраняют открытие в журнале. Первое наблюдение фиксируется, когда игрок подходит достаточно близко. Уровни отношений: Unknown (0), Familiar (1), Trusted (2), Devoted (3). Доверенные существа могут следовать за магом и участвовать в совместных испытаниях.

| ID | Существо | Первая область | Поведение в коде | Роль / особые условия |
|---|---|---|---|---|
| `candle_wisp` | **Candle Wisp** | The Hollow Sanctum (0) | Парит вокруг точки появления, оставляет искры. | Хранит тему тепла; NG+ испытание — три ember-маркера; благословение Ember Orbit. |
| `hush_moth` | **Hush Moth** | The Hollow Sanctum (0) | Летает по широкой орбите и отдаляется при приближении игрока. | Связана с тишиной и эхом; NG+ последовательность ПРАВО → ЛЕВО → ЦЕНТР; Wing Trail. |
| `rootling` | **Rootling** | The Rootbound Vestibule (1) | Двигается вдоль корневой дорожки, отступает при слишком близком подходе; при доверии следует за игроком. | Участвует в Root Ward; для NG+ личного испытания нужен Trusted (уровень 2); Rootstep. |
| `stone_listener` | **Stone Listener** | The Veiled Reliquary (2) | При приближении медленно подходит к игроку и реагирует кольцами слуха. | Его NG+ испытание требует сначала пройти три огня Afterglow; Resonance Pulse. |
| `veil_watcher` | **Veil Watcher** | The Veiled Reliquary (2) | Почти неподвижно наблюдает из тени, отступает при сближении. | Подсказывает скрытый проход из Rain Archive; в NG+ ждёт восстановления памяти Candle Wisp; Veil Afterimage. |

### Система спутников
- Положительные ответы в диалогах повышают доверие; уровни и выборы сохраняются в активном слоте.
- При Familiar существо начинает вести себя дружелюбнее; при Trusted/Devoted может следовать за магом.
- У каждого спутника есть отдельные диалоги, визуальные состояния, звуковые ответы и личное воспоминание.
- Все пять нужны для Concordance Pulse и некоторых поздних испытаний.
- NG+ награды: Ember Orbit, Wing Trail, Rootstep, Resonance Pulse, Veil Afterimage.

## 3. Враждебные существа

В текущем коде есть три вида противников, размещённые в шести комнатных экземплярах. Побеждённые враги отмечаются флагами `enemy_defeated_<id>`.

| Вид | Экземпляры / комнаты | HP при создании | Поведение и атака |
|---|---|---:|---|
| **Hollowling** | `hollowling_03` (Echo Gallery, 3), `hollowling_06` (Rootbound Observatory, 6) | 3 | Преследует игрока; на близкой дистанции готовит короткий рывок. |
| **Thorn Stalker** | `thorn_stalker_04` (Rain Archive, 4), `thorn_stalker_07` (First Dawn Vault, 7) | 4 | Преследует игрока и выпускает направленный шип. |
| **Ash Wraith** | `ash_wraith_05` (Silent Conservatory, 5), `ash_wraith_08` (The Keeper’s Wake, 8) | 3 / 4 | Преследует и совершает скачок к позиции игрока. |

Враг начинает действовать при приближении. Для Thorn Stalker есть отдельный летящий снаряд; у Ash Wraith — скачок к рассчитанной точке. Повторный запуск комнаты не возвращает врага, если его флаг победы сохранён.

## 4. Все комнаты

Индексы — значения `ROOM_NAMES` и `room_index` в игре. Некоторые области открываются только через сюжетные флаги, загадки или New Game+.

| № | Комната | Назначение | Условие доступа / ключевое открытие |
|---:|---|---|---|
| 0 | **The Hollow Sanctum** | Стартовая область, алтарь, первый сундук, Candle Wisp и Hush Moth. | Начало новой игры. |
| 1 | **The Rootbound Vestibule** | Центральный ранний узел, Rootling, второй сундук. | Выход из стартовой комнаты. |
| 2 | **The Veiled Reliquary** | Тайная ранняя комната, Stone Listener, Veil Watcher и сундук. | Rootbound Key открывает проход из комнаты 1. |
| 3 | **The Echo Gallery** | Колокольная загадка и первый Hollowling. | Боковой проход из Rootbound Vestibule. |
| 4 | **The Rain Archive** | Зеркальная загадка и Thorn Stalker. | Решить колокольную загадку в Echo Gallery: ПРАВО → ЛЕВО → ЦЕНТР. |
| 5 | **The Silent Conservatory** | Silent Bloom, Ash Wraith и ранние памятные предметы. | Найти скрытый шов в Rain Archive после подсказки Veil Watcher. |
| 6 | **The Rootbound Observatory** | Звёздные столпы и Hollowling. | Завершить Fivefold Concordance в Root Hollow. |
| 7 | **The First Dawn Vault** | Пять спутников, скрытые воспоминания и Thorn Stalker. | Starroot Lens + Concordance Pulse всех пяти доверенных спутников. |
| 8 | **The Keeper’s Wake** | Rootkeeper, пять печатей и Ash Wraith. | Открывается после воспоминаний First Dawn Vault. |
| 9 | **The Unwritten Room** | Выбор первой концовки и Dawn Remnant. | Открывается после откровения Rootkeeper. |
| 10 | **The Afterglow Chamber** | Послесюжетная страница и три испытания Afterglow. | После первой записанной концовки. |
| 11 | **The Fivefold Crossing** | Пять личных NG+ испытаний спутников. | New Game+ после всех трёх основных концовок. |
| 12 | **The Mirror Orchard** | Зеркальная последовательность. | Все пять NG+ испытаний спутников. |
| 13 | **The Heart of Afterglow** | Финальный страж NG+ и Afterglow Crown. | Зеркала комнаты 12: ПРАВО → ЛЕВО → ЦЕНТР. |
| 14 | **The Sixth Light Sanctum** | Поздняя область шестого света и путь к аренам. | Третий цикл и выполнение всех NG+ требований, включая испытания, три тайные комнаты, Afterglow page и стража. |
| 15 | **The Root Cathedral** | Арена THE ROOT-CROWNED. | Проход из Sixth Light Sanctum после появления `sixth_light_scene_seen`. |
| 16 | **The Glass Ossuary** | Арена THE MIRROR ABBESS. | Победа в Root Cathedral открывает следующий проход. |
| 17 | **The Eclipse Crucible** | Арена THE ECLIPSE SERAPH. | Победа в Glass Ossuary открывает следующий проход. |
| 18 | **The Crownroot Reliquary** | Тайная камера CROWNROOT WARDEN. | Победить THE ROOT-CROWNED; скрытый портал арены ведёт в эту комнату. |
| 19 | **The Shattered Reflection** | Тайная камера GLASS CHOIR MATRON. | Победить THE MIRROR ABBESS. |
| 20 | **The Starless Choir** | Тайная камера NULLSTAR ARCHON и портал к четвёртой странице. | Победить THE ECLIPSE SERAPH. |
| 21 | **The Unwritten Throne** | THE FIRST WITNESS и три рунических воспоминания. | Полностью пройти сцену четвёртой концовки THE UNWRITTEN STAR. |

## 5. Загадки, последовательности и награды

| Область | Загадка / последовательность | Условие | Результат |
|---|---|---|---|
| Echo Gallery (3) | Колокола: **ПРАВО → ЛЕВО → ЦЕНТР** | Ввести без ошибки; прогресс сохраняется. | Открывает Rain Archive. |
| Rain Archive (4) | Зеркала: **ЦЕНТР → ПРАВО → ЛЕВО** | Решить после колоколов. | Запись в журнал и скрытый путь к Conservatory с подсказкой Watcher. |
| Silent Conservatory (5) | Rootling + Hush Moth | Получить доверие обоих и взаимодействовать с живой стеной / Silent Bloom. | Root Hollow, Dewglass Seed, Echo Thimble. |
| Root Hollow | Root Ward → Echo Chime | Rootling и Hush Moth должны быть Trusted; активировать способности в указанном порядке. | Rootheart Lantern, Mothsong Spindle. |
| Root Hollow | Glass Leaf Memory: **ПРАВО → ЛЕВО → ЦЕНТР** | Завершить первое совместное испытание. | Silver Fern Heart, Hush Bell Fragment. |
| Root Hollow | Fivefold Concordance: **ПРАВО → ЦЕНТР → ЛЕВО** | Нужны три доверенных спутника. | Fivefold Seed, Concordance Compass; путь к Observatory. |
| Rootbound Observatory (6) | Столпы: **ЛЕВО → ПРАВО → ЦЕНТР** | Активировать три звёздных столпа. | Starroot Lens. |
| Observatory → First Dawn Vault | Concordance Pulse | Starroot Lens и Trusted-отношения со всеми пятью спутниками. | Открывает First Dawn Vault; Nightroot Crown и First Dawn Seed. |
| First Dawn Vault (7) | Камни памяти: **ЦЕНТР → ЛЕВО → ПРАВО** | После Concordance Pulse. | Last Star Fragment; открывается путь к Keeper’s Wake. |
| The Keeper’s Wake (8) | Печати: **Wisp → Rootling → Watcher → Moth → Listener** | Все пять спутников должны быть Trusted. | Rootkeeper раскрывает природу пяти воспоминаний; Keeper Thread. |
| The Unwritten Room (9) | Выбор концовки | Первая концовка доступна после Rootkeeper. Тайная требует все три скрытые памяти и Rootkeeper’s vow. | The First Dawn / The Returning Voices / The Unwritten Keeper. |
| Afterglow Chamber (10) | Три послесюжетных испытания | Испытания света, связей спутников и финальной страницы; для последнего нужны все три основные концовки и скрытые памяти. | Путь в New Game+. |
| Fivefold Crossing (11) | Пять персональных испытаний | Все пять спутников; индивидуальные условия перечислены в NG+ журнале. | Пять благословений и путь к Mirror Orchard. |
| Mirror Orchard (12) | **ПРАВО → ЛЕВО → ЦЕНТР** | Все пять личных испытаний NG+. | Открывает Heart of Afterglow. |
| Heart of Afterglow (13) | Последовательность стража | 3/4/5 рун для Story/Standard/Eclipse; паттерн также меняется по циклу. | Afterglow Crown и shard цикла. |
| Sixth Light Sanctum (14) | Финальная проверка цикла | Цикл 3+, три NG+ комнаты, пять личных квестов, зеркала, Afterglow page, страж, три основных концовки и все скрытые памяти; также должны быть сохранены мета-флаги открытия комнат и спутников по циклам. | Sixth Light. |
| The Crownroot Reliquary (18) | **ЛЕВО → ЦЕНТР → ПРАВО** | После победы над Root-Crowned. | Crownroot Tear. |
| The Shattered Reflection (19) | **ПРАВО → ЛЕВО → ЦЕНТР** | После победы над Mirror Abbess. | Abbess Mirrorheart. |
| The Starless Choir (20) | **ЦЕНТР → ПРАВО → ЛЕВО** | После победы над Eclipse Seraph. | Seraph Choir Ember. |
| The Unwritten Throne (21) | Root: **ЛЕВО → ПРАВО → ЦЕНТР**; Reflection: **ЦЕНТР → ЛЕВО → ПРАВО → ЦЕНТР**; Star: **ПРАВО → ЦЕНТР → ЛЕВО → ПРАВО → ЛЕВО** | Доступ после четвёртой концовки; неверный символ сбрасывает текущую последовательность. | После трёх испытаний First Witness открывает финальную сцену и Witness Lantern. |

## 6. Боссы и стражи

### Главные боссы арен

| Босс | Арена | Фазы | Атаки | Обычная награда | Безупречная награда |
|---|---|---:|---|---|---|
| **THE ROOT-CROWNED** | The Root Cathedral (15) | 3 обычные + условная секретная четвёртая | Root Bloom, Root Lash, Seedfall | Verdant Heart | Crownroot Essence |
| **THE MIRROR ABBESS** | The Glass Ossuary (16) | 3 обычные + условная секретная четвёртая | Mirror Lance, Mirror Split, Shard Rain | Prism of Silence | The Abbess’s True Reflection |
| **THE ECLIPSE SERAPH** | The Eclipse Crucible (17) | 3 обычные + условная секретная четвёртая | Eclipse Wave, Cross, Starfall | Eclipse Mantle | Seraph Starheart |

Доступ к следующей арене и соответствующей тайной камере открывается после победы над текущим боссом. Безупречный трофей связан с тем, что игрок не получил урон во время боя; точное состояние хранится в логике боя.

### Секретные боссы

| Босс | Камера | HP / фазы | Атаки | Награда за победу |
|---|---|---|---|---|
| **CROWNROOT WARDEN** | The Crownroot Reliquary (18) | 12 HP, 3 фазы: >8, >4, затем финальная | Crown Bloom, Thorn Arc, Root Cage | Предмет Crownroot Warden + концовка The Root Remembers |
| **GLASS CHOIR MATRON** | The Shattered Reflection (19) | 12 HP, 3 фазы | Glass Chorus, Mirror Step, Shard Hymn | Предмет Glass Choir Matron + The Last True Reflection |
| **NULLSTAR ARCHON** | The Starless Choir (20) | 12 HP, 3 фазы | Null Pulse, Void Orbit, Starfall | Предмет Nullstar Archon + The Quiet Between Stars |

После победы в тайной камере появляется трёхрунное испытание; только после него можно забрать отдельную редкую реликвию камеры. Если сумка заполнена, награда остаётся ожидающей у центральной печати.

### Страж New Game+

**THE LAST ECHO / Afterglow Guardian** — символическое испытание, а не один из трёх боссов арен. Последовательность зависит от сложности (Story, Standard, Eclipse) и варианта цикла. Победа открывает Afterglow Crown и один shard текущего цикла.

## 7. Концовки и повторный просмотр

В игре есть две связанные, но разные сюжетные линии концовок.

### Первая история — Rootkeeper
| Концовка | Флаг сохранения | Условие | Содержание |
|---|---|---|---|
| **The First Dawn** | `ending_memory` | Завершить путь Rootkeeper и выбрать сохранение воспоминаний. | Маг несёт память пяти спутников дальше. |
| **The Returning Voices** | `ending_release` | Завершить путь Rootkeeper и выбрать возвращение голосов миру. | Спутники становятся частью света и звуков мира. |
| **The Unwritten Keeper** | `ending_secret` | Найти три скрытые памяти и принять Rootkeeper’s Secret Vow. | Тайная версия завершения с новым светом за пределами карты. |

Три названные концовки нужны для New Game+. Они сохраняются отдельно и могут быть открыты в одном слоте.

### Секретная история трёх камер
| Сцена | Флаг галереи | Условие открытия | Повтор |
|---|---|---|---|
| **The Root Remembers** | `secret_ending_crownroot` | Победить CROWNROOT WARDEN. | Да, 9 секунд. |
| **The Last True Reflection** | `secret_ending_glass_choir` | Победить GLASS CHOIR MATRON. | Да, 9 секунд. |
| **The Quiet Between Stars** | `secret_ending_nullstar` | Победить NULLSTAR ARCHON. | Да, 9 секунд. |
| **The Unwritten Star** | `secret_ending_fourth_unlocked` / завершение `secret_ending_fourth_complete` | Открывается после трёх предыдущих секретных концовок; четвёртая сцена длится 18 секунд. | Да, пять этапов. |
| **The First Witness** | `unwritten_witness_complete` | Завершить три испытания Unwritten Throne и финальную сцену; сцена длится 22 секунды. | Да, шесть этапов. |

За все три первые секретные концовки выдаются Triune Coda и Threefold Seal. Полный просмотр The Unwritten Star даёт Unwritten Star; полный просмотр The First Witness — Witness Lantern. Если сумка полна, предмет сохраняется как ожидающая награда.

### The Sixth Light
Флаг — `ending_cycle_secret`. Это отдельная финальная сцена New Game+, а не один из пяти пунктов текущей галереи секретных камер. Требует цикл 3+, все три основные Rootkeeper-концовки, все скрытые воспоминания, пять NG+ испытаний, три NG+ комнаты, Mirror Orchard, Afterglow page и победу над стражем; дополнительно проверяются сохранённые мета-открытия всех комнат и спутников в циклах.

## 8. Сохранение и прогресс

- Три независимых слота; сумка — шесть ячеек.
- Флаги комнат, врагов, сундуков, отношений, загадок, наград и концовок сохраняются на слот.
- Неверный ответ в большинстве последовательностей сбрасывает текущий прогресс, но не удаляет уже завершённые испытания.
- Старое сохранение переносится в слот 1.
- Индекс комнаты должен поддерживать весь диапазон 0–21. Исправление загрузчика в этой версии документации устраняет старое ограничение, которое отбрасывало комнату 21 при загрузке сохранения.

## 10. Полный бестиарий

Игра открывает записи поэтапно. Обычный враг заносится в журнал при приближении на 190 px. Босс открывает первую заметку при входе в его комнату. После победы открывается полная карточка. Флаги открытия и победы сохраняются в активном слоте.

### Обычные враги

#### Hollowling
- **Места:** Echo Gallery (3), Rootbound Observatory (6); `hollowling_03`, `hollowling_06`.
- **Здоровье:** 3 HP.
- **Поведение:** преследование в пределах 190 px, скорость около 21 px/s; у игрока готовит рывок при сближении.
- **Атака:** wind-up около 0,58 s, короткий dash; cooldown около 1,8 s, recovery около 0,72 s.
- **Визуальные состояния:** idle, wind-up, hit flash, dissolve.
- **Уязвимость:** применять реликвию после завершения атаки; Ember Locket и Sealed Relic наносят 2 вместо 1 урона.
- **Награда:** 2 Ash Shards и Ashglass Heart. Если сумка заполнена, редкая реликвия попадает в очередь ожидающих наград.
- **Открытие записи:** приблизиться на 190 px; полная запись после победы над одним из экземпляров.

#### Thorn Stalker
- **Места:** Rain Archive (4), First Dawn Vault (7); `thorn_stalker_04`, `thorn_stalker_07`.
- **Здоровье:** 4 HP.
- **Поведение:** преследует со скоростью около 27 px/s.
- **Атака:** wind-up около 0,72 s, затем направленный шип со скоростью 105 px/s и временем жизни 1,7 s; cooldown около 2 s, recovery около 0,72 s.
- **Визуальные состояния:** три шипа на короне, светящиеся глаза, кольцо телеграфа, попадание и растворение.
- **Уязвимость:** уйти с линии снаряда и атаковать после запуска; Ember Locket / Sealed Relic наносят 2 урона.
- **Награда:** 3 Ash Shards и Thornbound Sigil; при заполненной сумке реликвия ожидает выдачи.
- **Открытие записи:** приблизиться на 190 px; полная запись после победы.

#### Ash Wraith
- **Места:** Silent Conservatory (5), The Keeper’s Wake (8); `ash_wraith_05`, `ash_wraith_08`.
- **Здоровье:** 3 HP в комнате 5, 4 HP в комнате 8.
- **Поведение:** преследует со скоростью около 18 px/s.
- **Атака:** wind-up около 0,9 s фиксирует позицию игрока, затем veil-step переносит призрака на точку в 34 px за этой отметкой; можно уклониться, сместившись во время подготовки. Cooldown около 1,8 s, recovery около 0,72 s.
- **Визуальные состояния:** парящий контур, бледные глаза, телеграф, hit flash и растворение.
- **Уязвимость:** покинуть предполагаемую точку приземления и атаковать после шага; Ember Locket / Sealed Relic наносят 2 урона.
- **Награда:** 4 Ash Shards и Wraithveil Cloak; при заполненной сумке реликвия ожидает выдачи.
- **Открытие записи:** приблизиться на 190 px; полная запись после победы.

### Главные боссы

#### THE ROOT-CROWNED
- **Арена:** The Root Cathedral (15).
- **Здоровье:** Story 8, Standard 10, Eclipse 12 HP.
- **Фазы:** три порога здоровья (>2/3, >1/3, финальная треть); при безупречном бое возможна IV фаза при 2 HP или ниже.
- **Атаки:** Root Bloom — радиальный импульс; Root Lash — вертикальные и горизонтальные корневые полосы; Seedfall — падающий семенной паттерн.
- **Визуальные состояния:** четырёхкадровый атлас idle/wind-up/hit, зелёная корона и корневые линии арены.
- **Уязвимость:** атаковать после окончания wind-up; Ember Locket и Sealed Relic наносят 2 HP.
- **Награды:** Verdant Heart; безупречный трофей Crownroot Essence.
- **Открытие записи:** вход в арену; полная запись после победы.

#### THE MIRROR ABBESS
- **Арена:** The Glass Ossuary (16).
- **Здоровье и фазы:** как у Root-Crowned; секретная IV фаза требует безупречного боя.
- **Атаки:** Mirror Lance — прицельный луч; Mirror Split — диагональные пересечения; Shard Rain — падающие осколки.
- **Визуальные состояния:** четырёхкадровый атлас idle/wind-up/hit, зеркальные колонны и орбитальные осколки.
- **Уязвимость:** атаковать после телеграфа; Ember Locket / Sealed Relic наносят 2 HP.
- **Награды:** Prism of Silence; безупречный трофей The Abbess’s True Reflection.
- **Открытие записи:** вход в арену; полная запись после победы.

#### THE ECLIPSE SERAPH
- **Арена:** The Eclipse Crucible (17).
- **Здоровье и фазы:** как у Root-Crowned; секретная IV фаза требует безупречного боя.
- **Атаки:** Eclipse Wave — расширяющаяся волна; Cross — пересекающиеся полосы; Starfall — удар по отмеченной области.
- **Визуальные состояния:** четырёхкадровый атлас idle/wind-up/hit, осколки затмения и тёмные колонны.
- **Уязвимость:** атаковать после окончания телеграфа; Ember Locket / Sealed Relic наносят 2 HP.
- **Награды:** Eclipse Mantle; безупречный трофей Seraph Starheart.
- **Открытие записи:** вход в арену; полная запись после победы.

### Секретные боссы

#### CROWNROOT WARDEN
- **Комната:** The Crownroot Reliquary (18); открывается после победы над THE ROOT-CROWNED.
- **Здоровье:** 12 HP; три фазы (12–9, 8–5, 4–1).
- **Атаки:** Crown Bloom, Thorn Arc, Root Cage; позже паттерны объединяются.
- **Визуальные состояния:** отдельный 12-кадровый SVG-атлас, корневой венец, wind-up и hit.
- **Уязвимость:** уйти из отмеченной зоны и атаковать после телеграфа; Ember Locket / Sealed Relic наносят 2 HP.
- **Награды:** реликвия Crownroot Warden и The Root Remembers; руны LEFT → CENTRE → RIGHT дают Crownroot Tear.
- **Открытие записи:** вход в комнату; полная запись после победы.

#### GLASS CHOIR MATRON
- **Комната:** The Shattered Reflection (19); открывается после победы над THE MIRROR ABBESS.
- **Здоровье:** 12 HP; три фазы.
- **Атаки:** Glass Chorus, Mirror Step, Shard Hymn; комбинации расширяются с фазами.
- **Визуальные состояния:** 12-кадровый SVG-атлас, кристаллические отражения и диагональные телеграфы.
- **Уязвимость:** покинуть сохранённую точку Mirror Step и диагональные линии Shard Hymn; атаковать после wind-up.
- **Награды:** реликвия Glass Choir Matron и The Last True Reflection; RIGHT → LEFT → CENTRE дают Abbess Mirrorheart.
- **Открытие записи:** вход в комнату; полная запись после победы.

#### NULLSTAR ARCHON
- **Комната:** The Starless Choir (20); открывается после победы над THE ECLIPSE SERAPH.
- **Здоровье:** 12 HP; три фазы.
- **Атаки:** Null Pulse, Void Orbit, Starfall; поздние фазы комбинируют паттерны.
- **Визуальные состояния:** 12-кадровый SVG-атлас, орбитальное кольцо и звёздные импульсы.
- **Уязвимость:** избегать радиуса Null Pulse, кольца Void Orbit и отмеченной точки Starfall; атаковать после wind-up.
- **Награды:** реликвия Nullstar Archon и The Quiet Between Stars; CENTRE → RIGHT → LEFT дают Seraph Choir Ember.
- **Открытие записи:** вход в комнату; полная запись после победы.

### AFTERGLOW GUARDIAN / THE LAST ECHO
- **Место:** Heart of Afterglow (13), доступно в New Game+ после Mirror Orchard.
- **Тип испытания:** руны и спутниковые удары, а не обычное снижение HP.
- **Фазы:** прогресс последовательности делит бой на ROOTKEEPER ECHO, MIRROR MATRIARCH и AFTERGLOW GUARDIAN.
- **Атаки:** I — Root Bloom / Root Lash; II — Mirror Lance / Mirror Split; III — Eclipse Wave / Cross / Seeking.
- **Телеграфы:** около 1,25 s в первой фазе и 1,05 s далее; интервалы 5,0 / 4,0 / 3,1 s с поправкой на сложность.
- **Визуальные состояния:** три формы, анимированный плащ/ореол, атакующие телеграфы и 7,5-секундное вознесение после победы.
- **Уязвимость:** последовательность из NG+ журнала меняется по циклу и сложности; правильные руны продвигают испытание, спутниковые атаки могут помогать.
- **Награды:** Afterglow Crown и осколок текущего цикла; после третьего цикла и полного набора условий открывается Sixth Light.
- **Открытие записи:** вход в комнату 13; полная запись после решения последовательности.

### Как раскрываются записи
- Обычный враг: запись открывается при расстоянии до 190 px.
- Босс арены, секретной камеры или Guardian: запись открывается при первом входе в соответствующую комнату.
- Победа раскрывает полную карточку с фазами, атаками, уязвимостями и наградами.
- Флаги открытия и победы сохраняются в активном слоте; три слота независимы.

## 12. Иллюстрированный бестиарий

**Атласы:** `assets/bestiary/hollowling_atlas.svg`, `thorn_stalker_atlas.svg`, `ash_wraith_atlas.svg`, `root_crowned_atlas.svg`, `mirror_abbess_atlas.svg`, `eclipse_seraph_atlas.svg`, `crownroot_warden_atlas.svg`, `glass_choir_matron_atlas.svg`, `nullstar_archon_atlas.svg`, `afterglow_guardian_atlas.svg`. Каждый файл содержит шесть отдельных кадров 64×64: портрет, фазы I–III и два кадра превью атак. Карточка бестиария анимирует кадры через TextureRect region, сохраняя чёткие пиксельные края.

**Заполнение:** 10 уникальных записей; процент вычисляется как число записей с флагом первого обнаружения / 10. Для обычных врагов требуется приблизиться на 190 px, для боссов — войти в соответствующую комнату. Победа открывает редкую запись происхождения. Открытия, победы и флаги `bestiary_lore_*` сохраняются в `journal.flags` активного слота; все три слота независимы.

**Сигналы:** `bestiary_discovery` сопровождает первое обнаружение; `bestiary_lore` — открытие редкого происхождения. Уведомления отображаются в верхней строке HUD.

**Просмотр:** кнопка фильтра циклически переключает ALL / CREATURES / ARENA / SECRET / GUARDIAN. Отдельная кнопка ORIGIN PAGES выводит только найденные страницы происхождения; закрытые записи остаются недоступными до выполнения условий.

**Достижения:** bestiary_achievement_25, _50, _75, _100 фиксируют этапы заполнения. Флаги хранятся в journal.flags активного слота; разблокировка сопровождается отдельным сигналом. Портрет появляется короткой scale-анимацией, затем показывает портрет, три фазы и две иллюстрации атак с мягким световым импульсом при смене фаз.

**Проверка ассетов:** 10 SVG-атласов × 6 кадров; превью фаз и атак не являются отдельными игровыми хитбоксами или боевыми симуляциями.

## 13. Проверка и точность каталога

**Проверено по исходникам:** 41 запись `ITEMS`; 22 названия комнат; пять дружелюбных существ; три вида противников (шесть размещённых экземпляров); три босса арен; три секретных босса; три основные концовки, три концовки секретных боссов, четвёртая сцена, сцена Первого Свидетеля и отдельная Sixth Light.

**Не подтверждено запуском:** Godot Editor parse, реальный игровой маршрут от начала до конца, баланс боёв, фактическое выпадение предметов на устройстве, сохранение/загрузка всех трёх слотов на Android. Документация не подменяет runtime-тестирование.

**Правило дальнейшего ведения:** при добавлении любого предмета, существа, комнаты, босса, загадки или концовки обновлять этот каталог и основную [GAME_WIKI.md](GAME_WIKI.md). Не помечать как доступное то, для чего в исходниках нет пути открытия или выдачи.


## Галерея существ и трофеи

Стартовое меню содержит кнопку `CREATURE GALLERY · TROPHIES`. Галерея выводит десять существ на отдельных страницах, увеличивает исходные пиксельные SVG-атласы без размытия, позволяет перелистывать шесть кадров (портрет, фазы I–III, атаки I–II) и менять масштаб ползунком 0.75–2.4×. Необнаруженные существа отображаются затемнёнными.

Секретные записи при первом открытии используют фиолетовый reveal tween и отдельный сигнал. Семь трофеев фиксируются флагами активного слота: `bestiary_trophy_root`, `_mirror`, `_seraph`, `_warden`, `_matron`, `_archon`, `_guardian`. Эти коллекционные отметки не занимают обычные ячейки инвентаря.

При обнаружении всех десяти существ устанавливается `bestiary_complete_reward_unlocked` и выдаётся предмет `bestiary_crown` (Crown of Ten Names). Если шесть слотов инвентаря заняты, `puzzle_states.bestiary_crown_pending` хранит награду до появления свободной ячейки. Меню показывает % обнаружения, число трофеев и статус короны. Состояние хранится в независимых файлах трёх слотов.


## Музей существ · четыре крыла

Кнопка `DEADONION · THE LIVING MUSEUM` открывает самостоятельную музейную экспозицию. Четыре крыла имеют собственные диорамы в изометрическом 2.5D-пиксельном стиле:

1. **COMMON HALL** — Hollowling, Thorn Stalker, Ash Wraith.
2. **BOSS WING** — Root-Crowned, Mirror Abbess, Eclipse Seraph, Afterglow Guardian.
3. **SECRET WING** — Crownroot Warden, Glass Choir Matron, Nullstar Archon.
4. **CROWN ROOM** — открывается при 100% обнаружения всех десяти существ.

Диорамы загружаются из четырёх отдельных SVG в `assets/bestiary/`. Они используют жёсткие пиксельные края и nearest-neighbour фильтрацию. Пьедестальный трофей имеет непрерывную покачивающуюся анимацию. Для каждого крыла предусмотрен отдельный аудиосигнал, а смена экспонатов воспроизводит звук перехода.

Навигация по экспонатам ограничена текущим крылом: обычные существа 0–2, аренные боссы 3–5 и 9, секретные боссы 6–8, зал короны — финальная запись. Шесть кадров каждой записи и масштаб портрета сохраняются в общей витрине. После победы над обоими вариантами обычного существа открываются золотистая редкая окраска портрета и скрытая запись; для боссов редкое эхо становится доступно после победы и второго цикла NG+.

**История слотов** — отдельный read-only просмотр трёх сохранений. ConfigFile загружает каждый слот отдельно и извлекает только флаги журнала и счётчик цикла: процент бестиария, трофеи, цикл NG+ и корону. Активный слот не меняется, данные не перезаписываются.

Новые ресурсы:
- `museum_common_hall.svg`
- `museum_boss_wing.svg`
- `museum_secret_wing.svg`
- `museum_crown_room.svg`
- `museum_trophy.svg`

Новые звуковые ключи: `bestiary_museum_common`, `bestiary_museum_boss`, `bestiary_museum_secret`, `bestiary_museum_crown`.


### Уникальные модели трофеев

В витрине отображается отдельная пиксельная модель трофея каждого босса: Root Sigil, Abbess Mirror Shard, Seraph Star, Warden Thorn, Choir Prism, Nullstar Seal и Afterglow Crest. Модель меняется вместе с выбранной записью и покачивается в циклической анимации. Crown Room имеет отдельный финальный экспонат с короной Ten Names; он доступен при открытии отметки 100%, даже если сама награда пока ожидает свободную ячейку инвентаря.


## Полный атлас окружения DEADONION

Для всех 22 игровых комнат добавлен общий тематический атлас `assets/environment/deadonion_environment_atlas.svg` размером 512×704. Это сетка 16×22 ячеек по 32×32 пикселя: каждая строка имеет собственную палитру комнаты, а столбцы разделяют материалы и архитектурные элементы. Атлас подключён непосредственно в `scripts/main.gd`; он используется при отрисовке пола, стен, арок, дверных проёмов, колонн, оснований, алтарей, мебели, растений, корней, кристаллов и настенных эмблем.

**Слои атласа по столбцам (слева направо):**
1. Базовая каменная плита пола.
2. Вариант пола со сколами и прожилками.
3. Прозрачная руническая вставка пола.
4. Каменная кладка стены.
5–7. Капитель, ствол и основание колонны.
8–10. Левая опора арки, верхний замковый камень и правая опора.
11. Дверная панель/портал.
12. Алтарь или реликварий.
13. Растение и корни.
14. Кристаллическая группа.
15. Мебель/саркофаг/шкаф.
16. Настенная эмблема или декоративный знак.

**Порядок строк:** 0–21 соответствует порядку комнат в `ROOM_NAMES`: The Hollow Sanctum, The Rootbound Vestibule, The Veiled Reliquary, The Echo Gallery, The Rain Archive, The Silent Conservatory, The Rootbound Observatory, The First Dawn Vault, The Keeper’s Wake, The Unwritten Room, The Afterglow Chamber, The Fivefold Crossing, The Mirror Orchard, The Heart of Afterglow, The Sixth Light Sanctum, The Root Cathedral, The Glass Ossuary, The Eclipse Crucible, The Crownroot Reliquary, The Shattered Reflection, The Starless Choir и The Unwritten Throne.

Рендеринг использует целочисленные области исходного атласа и ближайшую фильтрацию в логическом кадре 640×360. Специальные сюжетные знаки, боссы, руны и эффекты поверх базовой архитектуры остаются отдельными слоями, чтобы не потерять механику и уникальные постановочные сцены.

## Дополнительный Pixel Art атлас и анимация окружения

`assets/environment/deadonion_room_detail_atlas.svg` — атлас 256×704 px (8×22 ячейки 32×32). Индексы строк совпадают с 22 комнатами из `ROOM_NAMES`; каждая строка имеет индивидуальную палитру и два уникальных декоративных объекта. Столбцы 2–3 — кадры растений, 4–5 — мерцающие кристаллы, 6–7 — факелы с двумя силуэтами пламени.

`_draw_room_details()` добавляет эти объекты в каждую комнату поверх основного 22-строчного атласа окружения. ` _draw_pixel_light()` формирует пиксельные ступенчатые световые пятна у двух факелов и двух кристаллических групп; яркость плавно меняется от синусоидального времени. 14 пылинок движутся по повторяемым траекториям. Перерисовка окружения запускается каждые 0,08 секунды, включая комнаты 0–7. Это декоративный слой: он не участвует в физике, навигации, столкновениях или сохранении прогресса.



### Очистка оставшихся процедурных декораций

Специальные комнаты больше не рисуют повторяющиеся процедурные стены и простые декоративные колонны поверх атласа. Удалены задники и простые декоративные подложки в комнатах 1, 2, 5–10, 11, 12 и 21; вместо них используются индивидуальные atlas-пропсы, растения, кристаллы и факелы. Сюжетные NPC, визуальные состояния загадок, руны и зеркальные интерактивные ворота оставлены отдельными слоями. Зеркальные ворота Mirror Orchard используют два анимированных кристаллических кадра из строки комнаты 12.


## Интерактивные пиксельные атласы загадок

Добавлен `assets/environment/deadonion_interactive_atlas.svg` (192×704, сетка 6×22 по 32×32). Для каждой комнаты есть тематические спрайты руны, печати, зеркальных ворот, алтаря, артефакта памяти и портального знака. Подключены к визуальным слоям комнат 0–9, 12 и 21; состояние подсветки связано с существующими флагами прогресса. Геометрия интеракций не менялась: проверки дистанции и индекс последовательности остались в прежних функциях взаимодействия.


## Интерактивные объекты и привязка к координатам

`_draw_room_interactives()` отображает объекты в каждой комнате 0–21 из `assets/environment/deadonion_interactive_atlas.svg`. Подборы отображаются через тип 4 по `PICKUPS[].position`; три сундука — через тип 3 по тем же позициям, что и `_get_nearby_chest()`. Порог подбора 42 px и радиус сундуков 44 px сохранены. Двери и порталы стоят на существующих координатах переходов: боковые проходы (60/580, 300), центральные/верхние порталы по фактическим точкам конкретных комнат, boss-victory порталы (320,90), пост-аренные руны из `_post_arena_rune_points(room_index)`, память-сигил (320,245), возврат (320,300), Unwritten Throne return (320,326).

Визуальная активность считывается из текущих quest flags / puzzle_states. Функции взаимодействия, проверки дистанции, сохранение трёх слотов и последовательности испытаний не изменялись. CI workflow проверяет импорт, парсер GDScript и headless запуск без экспорта APK.


## Анимации интерактивных Pixel Art объектов

Визуальный helper _draw_interactive_pixel_effect() обслуживает шесть категорий атласа: руны (0), печати (1), зеркальные врата (2), алтари/реликварии (3), реликвии (4), порталы (5). Для них рисуются отдельные пиксельные циклы свечения, искр, вращающихся дуг, парения и осколков. Анимации используют ambient_clock; частота перерисовки остаётся прежней. Визуальный код не создаёт collision shapes и не изменяет puzzle_states, quest flags, позиции или радиусы интеракции. Тест проверяет наличие всех шести веток и эффекта разрушения печати.


## Динамическое окружение

Функция _draw_environmental_motion() добавляет детерминированные Pixel Art эффекты: ступенчатый туман во всех 22 комнатах, пыль, покачивающиеся корни, биолюминесцентные грибы, водопады/капли и короткие отражения. Визуальные группы распределены по тематическим комнатам; анимация использует ambient_clock и существующую частоту перерисовки. Никаких новых физических объектов, collision shapes, таймеров или систем частиц не создаётся. Количество отрисовок ограничено фиксированными циклами для Android.


### Проверка переходов и производительности

В CI добавлен отдельный headless-тест переходов по всем 22 комнатам в прямом и обратном порядке. Проверяются индекс комнаты, допустимые координаты появления, нулевая скорость после перехода и отсутствие самопроизвольного сдвига игрока на трёх кадрах простоя. Для анимаций окружения установлены статические лимиты циклов и запрет на изменение игровых координат/состояния и создание дополнительных узлов; перерисовка ограничена 12,5 раза в секунду.


## Покадровые анимации окружения

Экологические эффекты используют отдельные четырёхкадровые состояния тумана, корней, грибов, водопадов и отражений. Общий animation tick — 6 кадров/с; отрисовка ограничена существующим интервалом 0,08 с. Все смещения округлены до целых пикселей. Водопады ограничены двумя потоками и четырьмя каплями на поток; остальные циклы также имеют фиксированные пределы. Эффекты остаются чисто визуальными: не создают узлы/частицы/физику и не изменяют позиции, скорость, столкновения, загадки или сохранения.


## Графические профили и ПК-управление

В OPTIONS доступны три графических профиля, сохраняемые независимо от файлов прохождения: LOW (минимальная фоновая плотность и 0,16 с на redraw), MEDIUM (сбалансированный профиль и 0,08 с), HIGH (повышенная плотность деталей и 0,05 с). Профиль регулирует количество комнатных пылинок, тумана, общей пыли, корней, грибов, водных капель, отражений и интенсивность свечения. Максимумы циклов фиксированы и проверяются статическим CI-тестом.

Стандартная раскладка ПК: WASD — движение; стрелки — направление выбора цели; Space — активная реликвия; Q — переключение реликвии; E — взаимодействие; I — инвентарь; Tab — журнал; Left Ctrl — выброс выбранного предмета в открытом инвентаре; Esc — пауза/настройки; F11 — полноэкранный режим. Клавиши переназначаются в меню OPTIONS и сохраняются в user://deadonion_settings.cfg. Сенсорный джойстик Android и существующая кнопка взаимодействия остаются активными.
