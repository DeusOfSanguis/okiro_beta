# `_template/` — скелет нового Okiro-аддона

Скопируй этот каталог под нужным именем (например, `_okiro_dungeons/`) и
сделай две замены:

1. Глобальная замена **в текстах файлов** `Template` → `Dungeons`,
   `template` → `dungeons`.
2. Переименуй папку `lua/okiro/template/` в `lua/okiro/dungeons/`.

После этого:

- редактируешь `addon.json` (title, description, tags),
- пишешь свою логику в `lua/okiro/<name>/modules/<feature>/sh|sv|cl_*.lua`,
- регистрируешь сетевые каналы в `core/sv_net.lua`,
- описываешь публичный API в `README.md` модуля,
- коммитишь.

Точка входа `lua/autorun/<name>_load.lua` уже настроена так, что она сама
ищет файлы по префиксам. Тебе достаточно положить файлы в нужные подпапки —
никаких ручных `include`/`AddCSLuaFile` не требуется.

## Правила, которые шаблон закрепляет

- ОДИН аддон → ОДИН namespace (`OKIRO.Template`).
- Файлы с префиксом — единственный способ обозначить scope. Без префикса —
  loader выдаёт warning и пропускает файл.
- Net-каналы регистрируются в одном месте (`core/sv_net.lua`).
- Хуки — с namespaced именем (`OKIRO.Template.<Tag>`).
- `lua/autorun/` содержит ровно один файл — точку входа.
