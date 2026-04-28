# LOTM — Public API

Namespace: `LOTM`. Все функции вызываются как `LOTM.<Subsystem>:<Method>(...)`.

## LOTM.Hitboxes

Динамические хитбоксы, привязанные к костям модели или мировым координатам.

### `LOTM.Hitboxes:Register(owner, params) → hitboxID`

| Поле          | Тип       | Обязательно | Описание                                                |
|---------------|-----------|-------------|---------------------------------------------------------|
| `id`          | string    | да          | Уникальный идентификатор хитбокса.                       |
| `bone`        | string    | нет         | Имя кости. Если задано — хитбокс прибивается к кости.    |
| `offset`      | Vector    | нет         | Смещение от кости / origin'а (`Vector(0,0,0)` по умолч). |
| `radius`      | number    | да          | Радиус сферы попадания.                                  |
| `damage`      | number    | да          | Базовый урон.                                            |
| `damageType`  | DMG_*     | нет         | Тип повреждения (`DMG_GENERIC` по умолч).                |
| `duration`    | number    | да          | Время жизни в секундах.                                  |
| `callback`    | function  | нет         | `function(attacker, victim, hitbox) end`                 |

Возвращает `hitboxID` — нужен для `Remove`.

### `LOTM.Hitboxes:Remove(hitboxID)`

Снимает хитбокс до истечения duration.

## LOTM.Abilities

Реестр способностей.

### `LOTM.Abilities:Register(def)`

| Поле          | Тип       | Описание                              |
|---------------|-----------|---------------------------------------|
| `id`          | string    | Уникальный ID способности.            |
| `name`       | string    | Имя для UI.                           |
| `description`| string    | Описание для UI.                      |
| `icon`       | string    | Путь к иконке (`materials/...png`).   |
| `cooldown`   | number    | Кулдаун в секундах.                   |
| `manaCost`   | number    | Стоимость в мане.                     |
| `onUse`      | function  | `function(ply, ability, slot) end`    |

### `LOTM.Abilities:GiveToPlayer(ply, abilityID, slot)`

Выдаёт способность игроку в указанный слот (1..`LOTM.Config.Abilities.MaxAbilities`).

## LOTM.Keybinds

Кейбинды (UI открывается по F4 или `lotm_keybinds`).

### `LOTM.Keybinds:Get(ply, action) → KEY_*`
### `LOTM.Keybinds:Set(ply, action, KEY_*)`
### `LOTM.Keybinds:Reset(ply)`

## LOTM.AttackSystem

Высокоуровневые атаки (см. `core/sh_attack_system.lua` и `sh_attack_registry.lua`).

### `LOTM.AttackSystem:Execute(ply, attackID)`

## События (hooks)

Все хуки получают namespaced имя `LOTM.<Tag>` и могут быть прослушаны:

| Хук                         | Когда вызывается                              |
|-----------------------------|-----------------------------------------------|
| `LOTM.HitboxHit`            | хитбокс задел жертву                          |
| `LOTM.AbilityUsed`          | игрок применил способность                    |
| `LOTM.AbilityCooldown`      | способность ушла на кулдаун                   |
| `LOTM.KeybindMenuOpened`    | открылось меню кейбиндов                      |

## Net-каналы

Все net-сообщения LOTM имеют префикс `LOTM.`:

- `LOTM.UseAbility`        — клиент → сервер: применить способность
- `LOTM.SyncKeybinds`      — клиент → сервер: сохранить кейбинды
- `LOTM.HitboxFeedback`    — сервер → клиент: визуальный эффект попадания
