# BrookHub

Hub script para **Brookhaven RP** — single file, sem dependências, UI própria pra mobile.

## load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/OWNER/brookhub/main/main.lua"))()
```

## features

### player
- walkspeed — slider 16 → 400
- jumppower — slider 50 → 600
- infinite jump
- fly + fly speed
- noclip (atravessar paredes)
- invisible
- anti-fling
- anti-void
- auto-afk

### car
- super speed + valor
- car noclip
- car float
- car no gravity
- car fly + velocidade
- reset car physics

### visual
- player esp (nome + distância + highlight)
- fullbright

### teleport
- lista de players → teleport
- teleport pra mira da câmera
- salvar / carregar waypoint

## executors

testado no formato de **Arceus X** e **Delta**. se a UI não aparecer, é o `CoreGui` protegido — o script já tem fallback pro `PlayerGui`.

## notas

- fly usa `Humanoid.MoveDirection` → funciona com o thumbstick nativo no mobile
- invisibilidade é client-side (transparência local). o servidor não vê.
- car usa `BodyVelocity` / `BodyForce` no `PrimaryPart` do modelo do veículo
