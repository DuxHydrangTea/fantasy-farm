# Chỉ mục dự án Fantasy Farm (`PROJECT_INDEX.md`)

> Tài liệu chỉ mục toàn diện được trích xuất trực tiếp từ mã nguồn tại commit `445ed20f`.

- **Engine:** Godot 4.8 (`Forward Plus`, renderer `d3d12` trên Windows)
- **Độ phân giải gốc:** `1920×1080`, stretch mode `canvas_items`, `default_texture_filter=0` (pixel art nearest)
- **Offline progress:** `gameplay/offline_progress_enabled=false` trong `project.godot` (có hỗ trợ mô phỏng chuồng/cây/công nhân theo ranh giới trạng thái)
- **Phiên bản Save Schema:** `v43` (`SaveSchema.VERSION` tại [`persistence/save_schema.gd`](persistence/save_schema.gd))
- **Quy mô mã nguồn:** **271** file `.gd` runtime/data/scene + **236** file `.gd` trong `tests/` + **18** file `.gd` preview trong `docs/` (tổng **525** file `.gd` dự án ngoài `addons/`)

## Mục lục

1. [Bản đồ thư mục cấp cao](#1-b%E1%BA%A3n-%C4%91%E1%BB%93-th%C6%B0-m%E1%BB%A5c-c%E1%BA%A5p-cao)
2. [Cấu hình khởi chạy, Autoload, Plugin, Layer & Input](#2-c%E1%BA%A5u-h%C3%ACnh-kh%E1%BB%9Fi-ch%E1%BA%A1y-autoload-plugin-layer--input)
3. [Kiến trúc hệ thống](#3-ki%E1%BA%BFn-tr%C3%BAc-h%E1%BB%87-th%E1%BB%91ng)
4. [Chỉ mục toàn bộ 271 GDScript theo phân hệ](#4-ch%E1%BB%89-m%E1%BB%A5c-to%C3%A0n-b%E1%BB%99-271-gdscript-theo-ph%C3%A2n-h%E1%BB%87)
5. [Chỉ mục Scene chính](#5-ch%E1%BB%89-m%E1%BB%A5c-scene-ch%C3%ADnh)
6. [Tài nguyên dữ liệu, Shader, Tileset & Bản địa hóa](#6-t%C3%A0i-nguy%C3%AAn-d%E1%BB%AF-li%E1%BB%87u-shader-tileset--b%E1%BA%A3n-%C4%91%E1%BB%8Ba-h%C3%B3a)
7. [Kiểm thử, Build Web & Script tự động hóa](#7-ki%E1%BB%83m-th%E1%BB%AD-build-web--script-t%E1%BB%B1-%C4%91%E1%BB%99ng-h%C3%B3a)
8. [Bản đồ tài liệu & Chỉ mục phụ trợ](#8-b%E1%BA%A3n-%C4%91%E1%BB%93-t%C3%A0i-li%E1%BB%87u--ch%E1%BB%89-m%E1%BB%A5c-ph%E1%BB%A5-tr%E1%BB%A3)

## 1. Bản đồ thư mục cấp cao

| Thư mục | Số file (trừ `.import`/`.uid`) | Vai trò chính |
|---|---:|---|
| [`world/`](world) | 8 | Scene khởi động, màn hình tải và thế giới chính (`FarmWorld`) |
| [`components/`](components) | 202 | Toàn bộ logic gameplay, AI, UI/HUD, cỏ GPU, thời tiết, công nhân, âm thanh |
| [`persistence/`](persistence) | 17 | Hệ thống lưu/tải JSON cục bộ, migration (`SaveSchema v43`), adapter thế giới |
| [`scripts/`](scripts) | 57 | Lớp `Resource` định nghĩa dữ liệu, helper domain thuần và script Python/QA/build web |
| [`scenes/`](scenes) | 1,861 | Scene `.tscn` cho nhân vật, vật nuôi, công trình, UI, cây, và 1.757 prop (`scenes/objects/`) |
| [`resources/`](resources) | 137 | Tài nguyên `.tres` cho shop, công thức bếp, nâng cấp, nhiệm vụ, đơn hàng, theme UI |
| [`animals/`](animals) | 128 | 64 `AnimalDefinition` và 64 `AnimalProductionDefinition` (`.tres`) |
| [`crops/`](crops) | 203 | 22 cây ruộng (`crops/field/`), berries, fruit trees, grapes bower (`.tres`) |
| [`flowers/`](flowers) | 125 | 30 loài hoa (`flowers/definitions/`), frame animation và asset chậu hoa |
| [`items/`](items) | 187 | 187 `ItemDefinition` `.tres` (hạt, cây, hoa, nông sản, mật, món nấu, thuốc, công cụ) |
| [`trees/`](trees) | 54 | 21 `TreeDefinition` `.tres` và texture cây ăn quả / cây gỗ |
| [`weather/`](weather) | 5 | 4 tài nguyên mây và 1 hạt mưa (`.tres`) |
| [`shaders/`](shaders) | 12 | 10 `.gdshader` và 2 `.gdshaderinc` (cỏ GPU, gió cây, focus, outline, che khuất, nước) |
| [`tilesets/`](tilesets) | 39 | 39 `TileSet` `.tres` cho đất, đường, hàng rào, nước, công trình, nội/ngoại thất |
| [`sprite_frames/`](sprite_frames) | 133 | 133 `SpriteFrames` `.tres` cho động vật, nhân vật, trang trí và thời tiết |
| [`localization/`](localization) | 2 | 2 file dịch gettext (`en.po`, `vi.po`) |
| [`assets/`](assets) | 1,494 | Tài nguyên gốc: sprite pixel art, font chữ, hiệu ứng và 114 file âm thanh |
| [`icons/`](icons) | 278 | 278 biểu tượng `.tres`/`.png` dùng cho UI, hạt, sản phẩm và công cụ |
| [`tests/`](tests) | 316 | 236 file `.gd` kiểm thử GUT (unit, integration, performance, support) |
| [`docs/`](docs) | 2,511 | Tài liệu thiết kế, tham chiếu runtime, kế hoạch triển khai, nhật ký QA và ảnh concept |
| [`xml_documents/`](xml_documents) | 264 | 264 file tài liệu XML class Godot phục vụ sinh `api-docs.html` |
| [`addons/`](addons) | 472 | 3 plugin đang bật: `godot_mcp_toolkit`, `gut`, `scatter2d` |
| [`graphify-out/`](graphify-out) | 1,046 | Knowledge graph tạo bởi Graphify tại commit `4c16504d` (chỉ `.md`/`.py`/`.json`/ảnh) |
| [`.agents/`](.agents) | 184 | Cấu hình skill (`godot`, `pixellab`, `browser-harness`) và workflow nội bộ |

> Thư mục phụ/tạo tự động khác: `.dist/` (bản build web), `.superpowers/`, `.thinkrail/`, `.zcode/`, `debug_saves/`, `output/`, `fantasy-farm/` (trống).

## 2. Cấu hình khởi chạy, Autoload, Plugin, Layer & Input

Tham chiếu trực tiếp: [`project.godot`](project.godot)

### Luồng khởi chạy & Autoload
- **Main scene:** [`world/start_menu.tscn`](world/start_menu.tscn) → [`world/loading_screen.tscn`](world/loading_screen.tscn) (tải bất đồng bộ `ResourceLoader`) → [`world/main_world.tscn`](world/main_world.tscn) (`FarmWorld`).
- **Autoloads (5):**
  1. `MCPRuntimeServer` → [`addons/godot_mcp_toolkit/runtime/mcp_runtime_server.gd`](addons/godot_mcp_toolkit/runtime/mcp_runtime_server.gd)
  2. `TimeManager` → [`components/time_manager.gd`](components/time_manager.gd) (`FarmClock`, qua `uid://carbh7lwvbqus`)
  3. `SaveManager` → [`persistence/save_manager.gd`](persistence/save_manager.gd) (`GameSaveManager`)
  4. `Language` → [`components/language_settings.gd`](components/language_settings.gd) (`GameLanguage`)
  5. `Sound` → [`components/farm_sound.gd`](components/farm_sound.gd) (`FarmSound`)
- **Editor Plugins đang bật:** `godot_mcp_toolkit`, `gut`, `scatter2d`.

### Physics 2D Layers & Input Actions
- **5 Layer vật lý 2D:** `1: World` | `2: Player` | `3: Animal` | `4: Interactable` | `5: Pond Water (People Only)`
- **22 Input Actions:**
  - **Di chuyển:** `move_left`, `move_right`, `move_up`, `move_down`, `click_move`
  - **Thanh công cụ:** `hotbar_1` .. `hotbar_9`, `hotbar_0`
  - **Nông nghiệp & Tương tác:** `use_item`, `farmer_tool`, `farmer_water`, `harvest`, `interact`
  - **Giao diện:** `toggle_inventory`, `ui_cancel`

## 3. Kiến trúc hệ thống

`FarmWorld` ([`world/main_world.gd`](world/main_world.gd)) đóng vai trò composition root: kết nối `FarmPlayer` và `FarmingController` từ scene, rồi khởi tạo/nối các phân hệ đất, thời tiết, cây lâu năm, ong, công nhân, kho, nấu ăn, đơn hàng, mục tiêu và persistence.

```mermaid
flowchart TD
    Start["StartMenu (world/start_menu.tscn)"] --> Load["LoadingScreen (world/loading_screen.tscn)"]
    Load --> World["FarmWorld (world/main_world.gd)"]
    Clock["TimeManager (FarmClock)"] -->|tick / before_tick| World
    Clock -->|tick| Farming["FarmingController + GrowthSchedule"]
    Clock -->|tick| Garden["FlowerGarden + FlowerPot"]
    Clock -->|tick| Trees["TreePlantation (FruitTree / TimberTree)"]
    Clock -->|tick| Apiary["ApiarySystem + HoneyGardenSystem"]
    Clock -->|tick| Weather["WeatherManager + DayNightComponent"]
    World --> Player["FarmPlayer (State, Movement, Nav, Interact, Inv, Wallet)"]
    World --> Pens["AnimalPen / PondPen (AnimalActor, Troughs, PenOfflineSim)"]
    World --> Workers["WorkerService (Scheduler, WorldBridge, NavSystem)"]
    World --> Services["Kho, Bep (ChefCooking), Don hang, Muc tieu, Shop & Nang cap"]
    World --> Grass["FarmGrassField (GPU MultiMesh Chunks)"]
    World --> Persist["WorldPersistence"] <--> SaveMgr["SaveManager (GameSaveManager)"]
    SaveMgr <--> Adapter["WorldStateAdapter"] <--> Schema["SaveSchema v43 + SaveCatalog"]
    SaveMgr <--> Repo["LocalSaveRepository (JSON)"]
```

## 4. Chỉ mục toàn bộ 271 GDScript theo phân hệ

> Danh sách đầy đủ toàn bộ file `.gd` runtime, dữ liệu resource, scene script và tool nội bộ (không bao gồm `tests/`, `addons/` và file probe trong `docs/`).

### 4.1. World & Khởi chạy (`world/`) — 3 file

Điểm vào game: menu chọn profile, màn hình tải bất đồng bộ và node gốc lắp ghép thế giới.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [world/loading_screen.gd](world/loading_screen.gd) | — | `Control` | 51 | Màn hình trung gian tải scene trang trại bằng ResourceLoader bất đồng bộ. Màn hình được vẽ trước khi yêu cầu tải và cho phép quay lại nếu tải thất bại. |
| [world/main_world.gd](world/main_world.gd) | `FarmWorld` | `Node2D` | 237 | Node gốc lắp ghép các hệ thống gameplay của trang trại. Player và FarmingController được gán trong scene. |
| [world/start_menu.gd](world/start_menu.gd) | — | `Control` | 138 | Menu khởi động để tiếp tục, tạo hoặc chọn trang trại trước khi tải thế giới. Phát mã profile và cờ profile mới khi người chơi yêu cầu mở trang trại. **Signals:** `profile_requested`. |

### 4.2. Người chơi, Di chuyển, Camera & Hoạt ảnh (`components/` lõi nhân vật) — 9 file

Điều khiển nhân vật người chơi, state machine, di chuyển, tìm đường click-move, che khuất và camera.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/animation_component.gd](components/animation_component.gd) | `AnimationComponent` | `Node` | 132 | Chọn và phát hoạt ảnh theo hành động và hướng nhìn của nhân vật. Hỗ trợ sprite một hướng, lật ảnh, hoạt ảnh dự phòng và ánh xạ hành động. **Signals:** `action_finished`. |
| [components/camera_zoom_component.gd](components/camera_zoom_component.gd) | `CameraZoomComponent` | `Node` | 107 | Điều khiển zoom camera bằng con lăn và cử chỉ pinch. Giới hạn zoom theo kích thước viewport và biên camera, chuyển mượt tới đích. Camera được điều khiển. |
| [components/farm_player.gd](components/farm_player.gd) | `FarmPlayer` | `CharacterBody2D` | 78 | Nhân vật người chơi sở hữu các tham chiếu tới thành phần di chuyển, hoạt ảnh, tương tác và giao diện. |
| [components/movement_component.gd](components/movement_component.gd) | `MovementComponent` | `Node` | 178 | Di chuyển CharacterBody2D cha bằng gia tốc, ma sát và đích tùy chọn. Hỗ trợ tìm đường vòng ngắn quanh vật cản bằng kiểm tra va chạm của body. |
| [components/player_audio_feedback.gd](components/player_audio_feedback.gd) | `PlayerAudioFeedback` | `Node` | 71 | Phát tiếng bước chân theo quãng đường thực tế và loại mặt đất. Đứng bị chặn, mở menu hoặc dịch chuyển xa không phát bước chân. Người chơi cung cấp vị trí và trạng thái. |
| [components/player_navigation_component.gd](components/player_navigation_component.gd) | `PlayerNavigationComponent` | `Node` | 474 | Tìm đường để người chơi tiếp cận điểm nhấp hoặc mục tiêu tương tác. Lưới điều hướng dùng kích thước va chạm thực của nhân vật và cache các ô đã kiểm tra. **Signals:** `focus_finished`, `focus_cancelled`. |
| [components/player_occlusion_overlay.gd](components/player_occlusion_overlay.gd) | — | `AnimatedSprite2D` | 192 | Tạo mask che khuất người chơi từ các sprite và tile tiền cảnh thực tế. SubViewport trong suốt được cập nhật trước khi vẽ; UI và màu màn hình không tham gia vào mask. |
| [components/state_component.gd](components/state_component.gd) | `StateComponent` | `Node` | 283 | Máy trạng thái điều khiển di chuyển, dùng công cụ và tưới của người chơi. Ưu tiên tương tác theo ngữ cảnh và khóa điều khiển khi menu hoặc hoạt ảnh thao tác đang mở. **Signals:** `state_changed`. |
| [components/visual_motion_component.gd](components/visual_motion_component.gd) | `VisualMotionComponent` | `Node` | 151 | Tạo chuyển động trình bày cho Sprite2D, AnimatedSprite2D hoặc Node2D hình ảnh. Pivot nằm trong tọa độ node cha của hình ảnh. **Signals:** `effect_started`, `effect_finished`. |

### 4.3. Đồng hồ, Ngôn ngữ & Âm thanh (`components/` hệ thống dùng chung) — 8 file

Đồng hồ mô phỏng trang trại (`TimeManager`), bản địa hóa và hệ thống phát âm thanh/nhạc nền.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/farm_atmosphere.gd](components/farm_atmosphere.gd) | `FarmAtmosphere` | `Node` | 113 | Trộn âm thanh môi trường và nhạc nền theo giờ và thời tiết. Hai voice nhạc crossfade; âm lượng chuyển dần theo delta khi mục tiêu thay đổi. Các bản nhạc và loop môi trường. |
| [components/farm_sound.gd](components/farm_sound.gd) | `FarmSound` | `Node` | 152 | Phát âm thanh theo sự kiện trình bày bằng pool voice có giới hạn. Các sự kiện có cooldown theo nhóm và biến thể liên tiếp được thay đổi khi có thể. **Signals:** `sound_played`. |
| [components/farm_soundscape.gd](components/farm_soundscape.gd) | `FarmSoundscape` | `Node2D` | 170 | Âm thanh môi trường vị trí cho vật nuôi, ong, bếp và hành động công nhân. Dùng pool cố định và tính khoảng cách từ chân người chơi. Bán kính nghe tiếng vật nuôi. |
| [components/language_settings.gd](components/language_settings.gd) | `GameLanguage` | `Node` | 22 | Thiết lập ngôn ngữ giao diện khi autoload vào scene tree. Ngôn ngữ mặc định. |
| [components/p0_sound_catalog.gd](components/p0_sound_catalog.gd) | — | `RefCounted` | 28 | Danh mục nạp sẵn các âm thanh cơ bản để tài nguyên được đưa vào bản xuất game. |
| [components/p1_sound_catalog.gd](components/p1_sound_catalog.gd) | — | `RefCounted` | 37 | Danh mục âm thanh động vật và hiệu ứng bổ sung; nguồn được ghi trong manifest âm thanh P1. |
| [components/p2_sound_catalog.gd](components/p2_sound_catalog.gd) | — | `RefCounted` | 11 | Danh mục âm thanh môi trường và nhạc lặp; nguồn được ghi trong manifest âm thanh P2. |
| [components/time_manager.gd](components/time_manager.gd) | `FarmClock` | `Node` | 81 | Đồng hồ chung cho mô phỏng trang trại. Chế độ phiên tiến theo delta, còn chế độ đồng hồ hệ thống hỗ trợ mô phỏng offline và nguồn thời gian thay thế trong kiểm thử. **Signals:** `tick`, `before_tick`. |

### 4.4. Kho đồ, Vật phẩm, Cửa hàng, Bán hàng & UI / Cảm ứng (`components/`) — 30 file

Túi đồ, thanh công cụ, chất lượng vật phẩm, ví tiền, cửa hàng, giao diện modal và điều khiển cảm ứng.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/farm_settings.gd](components/farm_settings.gd) | — | `TradeMenu` | 190 | Menu cài đặt ngôn ngữ, kích thước giao diện và âm lượng, đồng bộ tùy chọn với ConfigFile. |
| [components/farm_ui.gd](components/farm_ui.gd) | `FarmUI` | `RefCounted` | 183 | Các kiểu dáng và tùy chọn giao diện dùng chung; cache theme theo tài nguyên nguồn. |
| [components/game_text.gd](components/game_text.gd) | `GameText` | `RefCounted` | 26 | Các hàm định dạng và dịch chuỗi tại lớp trình bày. Mã model, khóa save và mã lỗi được giữ độc lập với ngôn ngữ. Dịch trường error của kết quả rồi thế các giá trị error_values. |
| [components/hotbar_ui.gd](components/hotbar_ui.gd) | `HotbarUI` | `CanvasLayer` | 193 | Hiển thị thanh công cụ, nút túi và phản hồi tương tác của người chơi. Bố cục và phím tắt thay đổi theo kích thước màn hình và thiết bị cảm ứng. |
| [components/inventory_component.gd](components/inventory_component.gd) | `InventoryComponent` | `Node` | 266 | Inventory theo ô với giới hạn chồng và chất lượng vật phẩm. Mỗi ô gồm resource item, tổng count và ba số lượng tiers. Các chồng đang dùng chỉ chứa một cấp chất lượng. **Signals:** `changed`, `capacity_blocked`. |
| [components/inventory_slot.gd](components/inventory_slot.gd) | `InventorySlot` | `TextureButton` | 250 | Nút hiển thị một ô kho, gồm biểu tượng, số lượng, chất lượng và trạng thái chọn. Trên thiết bị chuột có thể kéo thả giữa các ô cùng kho nếu dữ liệu nguồn còn hợp lệ. |
| [components/inventory_ui.gd](components/inventory_ui.gd) | `InventoryUI` | `CanvasLayer` | 336 | Giao diện túi đồ cập nhật theo tín hiệu; InventoryComponent thực hiện các thao tác chuyển vật phẩm. |
| [components/item_collector.gd](components/item_collector.gd) | `ItemCollector` | `Area2D` | 46 | Cảm biến tìm vật phẩm rơi trong vùng hút và chuyển chúng vào inventory. Phát vật phẩm và số lượng thực nhận khi đống đồ bay đến nơi. **Signals:** `item_acquired`. |
| [components/item_gain_feedback.gd](components/item_gain_feedback.gd) | `ItemGainFeedback` | `Node2D` | 150 | Hiển thị popup và hiệu ứng khi người chơi thực sự nhận hoặc thu hoạch vật phẩm. Không dùng inventory.changed làm sự kiện nhận đồ vì mua hoặc tải cũng đổi túi. |
| [components/item_gain_popup.gd](components/item_gain_popup.gd) | `ItemGainPopup` | `Node2D` | 107 | Popup tạm trong thế giới hiển thị số vật phẩm nhận hoặc thông báo. Popup bay lên, mờ dần và tự xóa; không nhận input. Định nghĩa vật phẩm để lấy biểu tượng. |
| [components/item_pickup.gd](components/item_pickup.gd) | `ItemPickup` | `Area2D` | 121 | Đống vật phẩm trong thế giới, có thể bay hình ảnh về collector và được nhặt. **Signals:** `collected`. |
| [components/item_quality.gd](components/item_quality.gd) | `ItemQuality` | `RefCounted` | 86 | Quy tắc chất lượng vật phẩm, thứ tự chọn cấp và cách hiển thị, định giá. Mỗi chồng thông thường có một cấp; định nghĩa vật phẩm vẫn được dùng chung. |
| [components/mobile_controls.gd](components/mobile_controls.gd) | `MobileControls` | `CanvasLayer` | 264 | Điều khiển cảm ứng chuyển thao tác vào hệ thống trạng thái, điều hướng và tương tác của người chơi. |
| [components/mobile_layout.gd](components/mobile_layout.gd) | `MobileLayout` | `RefCounted` | 56 | Cung cấp chế độ cảm ứng, tỉ lệ điểm và vùng an toàn cho HUD; số đo web được cache ngắn hạn. |
| [components/modal_slide.gd](components/modal_slide.gd) | — | `Node` | 45 | Hiệu ứng trượt vào và ra cho nội dung modal trên canvas. Thuộc tính di chuyển và giá trị gốc được chọn khi cấu hình. Tween hiện tại, nếu có. |
| [components/produce_sale_service.gd](components/produce_sale_service.gd) | `ProduceSaleService` | `RefCounted` | 110 | Bán nông sản theo bảng giá và cấp chất lượng được chọn. Chuẩn bị toàn bộ nội dung túi sau giao dịch trước khi ghi ví và inventory. **Signals:** `sold`. |
| [components/produce_sales_ui.gd](components/produce_sales_ui.gd) | `ProduceSalesUI` | `TradeMenu` | 245 | Giao diện bán nông sản theo chất lượng; dịch vụ bán chịu trách nhiệm thay đổi kho và tiền. |
| [components/shop_interaction.gd](components/shop_interaction.gd) | `ShopInteraction` | `Node` | 51 | Tìm điểm bán hàng hoặc biển mở rộng đất gần người chơi và điều phối menu tương tác. |
| [components/shop_merchant.gd](components/shop_merchant.gd) | `ShopMerchant` | `PhysicsBody2D` | 230 | Điểm tương tác thương nhân gắn vào nhân vật scene, mở menu tương ứng cho người chơi trong tầm. Specialized merchant panels can reuse prompts without retaining an unused shop. |
| [components/shop_service.gd](components/shop_service.gd) | `ShopService` | `RefCounted` | 107 | Báo giá và thực hiện mua vật phẩm trong cửa hàng. Chuẩn bị toàn bộ nội dung túi trước khi ghi ví và inventory, đồng thời phối hợp giới hạn mua gỗ hằng ngày khi lựa chọn là gỗ. **Signals:** `purchased`. |
| [components/shop_ui.gd](components/shop_ui.gd) | `ShopUI` | `TradeMenu` | 497 | Giao diện cửa hàng cho danh mục vật phẩm, vật nuôi và nâng cấp của thương nhân. |
| [components/tool_selection_component.gd](components/tool_selection_component.gd) | `ToolSelectionComponent` | `Node` | 132 | Quản lý lựa chọn thanh công cụ, nguồn hạt trong kho và trạng thái các menu loại trừ nhau. Revision thay đổi khi lựa chọn đổi để thao tác đang diễn ra không tiêu nhầm vật phẩm. **Signals:** `selection_changed`, `inventory_visibility_changed`, `shop_visibility_changed`, `objectives_visibility_changed`. |
| [components/touch_gesture_router.gd](components/touch_gesture_router.gd) | `TouchGestureRouter` | `RefCounted` | 97 | Phân loại và giữ quyền xử lý từng ngón chạm tới khi nhả, phân biệt điều khiển UI và cử chỉ thế giới. **Signals:** `movement_changed`, `action_requested`, `tapped`, `pinched`, `pinch_started`. |
| [components/touch_quantity_component.gd](components/touch_quantity_component.gd) | `TouchQuantityComponent` | `Node` | 86 | Thêm nút tăng giảm lớn cho SpinBox khi dùng giao diện cảm ứng. SpinBox được điều khiển. |
| [components/touch_scroll_gesture.gd](components/touch_scroll_gesture.gd) | `TouchScrollGesture` | `RefCounted` | 96 | Xử lý kéo cuộn cảm ứng trong UI, kể cả thiết bị lai và chế độ xem thử. Khi vượt ngưỡng kéo, gửi thông báo cuộn để hủy lần nhấn nút đang chờ. Viewport được tìm ScrollContainer. |
| [components/trade_menu.gd](components/trade_menu.gd) | `TradeMenu` | `CanvasLayer` | 88 | Vòng đời chung của menu giao dịch dạng modal; lớp giao diện con cung cấp nội dung và lệnh. **Signals:** `visit_started`, `models_changed`. |
| [components/ui_scale_component.gd](components/ui_scale_component.gd) | `UIScaleComponent` | `Node` | 87 | Điều chỉnh tỉ lệ CanvasLayer và kích thước ảo của root cho desktop và cảm ứng. Vùng an toàn được trừ khỏi kích thước khả dụng; input theo transform canvas. **Signals:** `layout_changed`. |
| [components/visual_value_row.gd](components/visual_value_row.gd) | `VisualValueRow` | `HBoxContainer` | 100 | Hàng giao diện hiển thị biểu tượng, giá trị và tooltip tên hoặc chất lượng. Biểu tượng xu dùng cho giá trị tiền. |
| [components/wallet_component.gd](components/wallet_component.gd) | `WalletComponent` | `Node` | 31 | Quản lý số xu nguyên của người chơi, được lưu dưới dạng giá trị nguyên. Số dư hợp lệ nằm trong khoảng từ 0 đến [constant MAX_COINS]. **Signals:** `changed`. |
| [components/wallet_hud.gd](components/wallet_hud.gd) | `WalletHUD` | `CanvasLayer` | 61 | HUD góc trên bên phải hiển thị số dư và nút mở cài đặt. Số xu cập nhật theo signal của ví và tooltip cập nhật khi đổi ngôn ngữ. Ví được gắn trước khi node sẵn sàng. |

### 4.5. Trồng trọt & Ô đất (`components/` nông nghiệp) — 10 file

Đất canh tác, cây trồng, lịch sinh trưởng min-heap, sâu cỏ, dấu đất màu mỡ và hiển thị thông tin hover.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/condition_badges.gd](components/condition_badges.gd) | — | `Node2D` | 93 | Bong bóng trong thế giới hiển thị các tình trạng đang có theo thứ tự cố định. Gốc node là đầu đuôi bong bóng; nơi gọi đặt gốc phía trên đối tượng. |
| [components/context_bars_component.gd](components/context_bars_component.gd) | `ContextBarsComponent` | `Node2D` | 162 | Điều phối trạng thái nhắm và hover để hiện thông tin cây, chậu và vật nuôi. Tìm cây dưới chuột qua các ô lân cận thay vì quét toàn bộ ruộng. Khoảng đệm khi kiểm tra chuột trên ảnh. |
| [components/crop.gd](components/crop.gd) | `Crop` | `Node2D` | 308 | Một cây trồng trên đồng, giữ tiến độ, chất lượng và tình trạng sâu cỏ. Tiến độ tính từ mốc trồng và hạn chín, có thể cập nhật trực tiếp sau offline. **Signals:** `conditions_changed`, `matured`. |
| [components/crop_condition_state.gd](components/crop_condition_state.gd) | — | `RefCounted` | 85 | Trạng thái sâu bệnh và cỏ dại của một cây trồng. Các giá trị ngẫu nhiên được chọn khi tạo và lưu lại để mô phỏng, tải lại hoặc tính sản lượng nhiều lần đều cho cùng kết quả. |
| [components/farming_action_component.gd](components/farming_action_component.gd) | `FarmingActionComponent` | `Node` | 132 | Kết nối động tác nông nghiệp của người chơi với ô đất và kho vật phẩm. Mục tiêu và nguồn hạt được chốt lúc bắt đầu; thay đổi thế giới chỉ xảy ra ở khung hình va chạm. |
| [components/farming_controller.gd](components/farming_controller.gd) | `FarmingController` | `Node` | 604 | Điều phối đất canh tác, cây trồng, độ ẩm và các thao tác gieo, tưới, chăm sóc, thu hoạch. Đồng bộ thay đổi với lịch sinh trưởng, thời tiết, đất mở khóa và hệ thống lưu. **Signals:** `soil_changed`, `action_committed`, `crop_planted`, `crop_harvested`, `crop_treated`, `quality_harvest_yielded` (+2). |
| [components/fertile_soil_overlay.gd](components/fertile_soil_overlay.gd) | `FertileSoilOverlay` | `Node2D` | 36 | Vẽ dấu đất màu mỡ đã mở bằng một node phía dưới actor và cây trồng. Dấu sáng hơn khi người chơi chọn hạt giống cây trồng và không mở menu. |
| [components/growth_schedule.gd](components/growth_schedule.gd) | `GrowthSchedule` | `RefCounted` | 79 | Hàng đợi thời hạn chuyển giai đoạn cây trồng dùng min-heap. Tham chiếu yếu không giữ cây đã thu hoạch. |
| [components/harvest_burst.gd](components/harvest_burst.gd) | `HarvestBurst` | `Node2D` | 60 | Hiệu ứng biểu tượng nông sản sau thu hoạch; giao dịch đã hoàn tất trước khi hiệu ứng chạy. |
| [components/soil_focus_component.gd](components/soil_focus_component.gd) | `SoilFocusComponent` | `Node2D` | 139 | Hiển thị ô đất đang nhắm hoặc vùng tác động của công cụ nâng cấp. Màu thể hiện ô sẵn sàng, hợp lệ nhưng thiếu vật tư, hoặc bị chặn. |

### 4.6. Hệ thống tương tác thống nhất (`components/interaction/`) — 6 file

Phân giải và hiển thị mục tiêu tương tác thống nhất (phím, click, cảm ứng) cùng hiệu ứng focus.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/interaction/crop_care_effect.gd](components/interaction/crop_care_effect.gd) | — | `Node2D` | 25 | Hiệu ứng biểu tượng sâu hoặc cỏ bay lên và mờ đi sau khi chăm sóc cây. Texture biểu tượng cỏ dại. |
| [components/interaction/interaction_presenter.gd](components/interaction/interaction_presenter.gd) | `InteractionPresenter` | `CanvasLayer` | 195 | Hiển thị nhãn hành động và phím tương tác gần mục tiêu hiện tại. Khi nhắm tổ ong, presenter cũng hiển thị phạm vi của tổ. Người chơi và cấu hình input đang sử dụng. |
| [components/interaction/interaction_resolver.gd](components/interaction/interaction_resolver.gd) | `InteractionResolver` | `RefCounted` | 146 | Chọn mục tiêu tương tác cho phím hành động hoặc vị trí nhấp trên thế giới. Mục tiêu cùng loại ưu tiên được so theo khoảng cách, rồi instance ID để kết quả ổn định trong scene. |
| [components/interaction/interaction_target.gd](components/interaction/interaction_target.gd) | `InteractionTarget` | `RefCounted` | 139 | Đại diện ngắn hạn có kiểu cho một mục tiêu tương tác trong scene. Loại mục tiêu quyết định kiểm tra, vị trí và nhãn hành động. Các loại mục tiêu được bộ phân giải hỗ trợ. |
| [components/interaction/plant_focus_effect.gd](components/interaction/plant_focus_effect.gd) | — | `Node` | 86 | Lớp sáng bán trong suốt theo texture và biến dạng gió của cây được nhắm. Shader dùng cho lớp sáng. |
| [components/interaction/player_interaction_component.gd](components/interaction/player_interaction_component.gd) | `PlayerInteractionComponent` | `Node` | 204 | Điều phối tương tác bằng phím và nhấp chuột của người chơi. Mục tiêu được nhấp ngoài tầm được giữ trong [member pending] trong lúc điều hướng. **Signals:** `feedback_changed`. |

### 4.7. Vật nuôi, Chuồng, Ao, Máng & Nâng cấp (`components/animals/` & liên quan) — 31 file

Vòng đời vật nuôi (nhu cầu, tuổi, bệnh, sản xuất, kiếm ăn, thủy cầm ao), mô phỏng offline, quản lý và mua bán.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/animal_info_panel.gd](components/animal_info_panel.gd) | `AnimalInfoPanel` | `CanvasLayer` | 80 | Bảng thông tin vật nuôi trong tọa độ màn hình. Mục tiêu dưới chuột được ưu tiên hơn mục tiêu theo hướng nhìn. Root giao diện được UIScaleComponent điều chỉnh. |
| [components/animal_trade_service.gd](components/animal_trade_service.gd) | `AnimalTradeService` | `RefCounted` | 209 | Mua bán vật nuôi sống cho trang trại của người chơi. Vật nuôi mua được thêm trực tiếp vào chuồng phù hợp. **Signals:** `purchased`, `sold`. |
| [components/animals/animal_actor.gd](components/animals/animal_actor.gd) | `AnimalActor` | `CharacterBody2D` | 328 | Actor vật nuôi kết nối nhu cầu, tuổi, sức khỏe, hành vi và sản xuất. **Signals:** `died`, `shore_ready_for_care`. |
| [components/animals/animal_behaviour_component.gd](components/animals/animal_behaviour_component.gd) | `AnimalBehaviourComponent` | `Node` | 318 | Máy trạng thái quyết định hành vi của một vật nuôi. Wander quản lý đích, Movement xử lý vật lý, Foraging tìm và dùng máng. **Signals:** `state_changed`. |
| [components/animals/animal_care_bubble.gd](components/animals/animal_care_bubble.gd) | — | `Node2D` | 103 | Bong bóng phản hồi chăm sóc đặt trên vật nuôi, tự mờ và biến mất sau hai giây. Mỗi vật nuôi chỉ có một bong bóng loại này; phản hồi mới làm mới bong bóng cũ. Số giây còn hiển thị. |
| [components/animals/animal_foraging_component.gd](components/animals/animal_foraging_component.gd) | `AnimalForagingComponent` | `Node` | 163 | Chọn máng, giữ chỗ, đi tới và nhận thức ăn hoặc nước cho vật nuôi. Behaviour quản lý trạng thái và hoạt ảnh; Needs quản lý các chỉ số no, nước. **Signals:** `serving_consumed`. |
| [components/animals/animal_growth_component.gd](components/animals/animal_growth_component.gd) | `AnimalGrowthComponent` | `Node` | 73 | Theo dõi tuổi và các mốc trưởng thành, hết tuổi thọ của một con vật. Tuổi được cập nhật độc lập với resource loài và trạng thái đói khát. Phát khi tuổi vượt mốc trưởng thành. **Signals:** `matured`, `lifespan_reached`, `age_changed`. |
| [components/animals/animal_healing_effect.gd](components/animals/animal_healing_effect.gd) | — | `Node2D` | 55 | Hiệu ứng hạt pixel màu đỏ mờ dần khi chữa vật nuôi. Thời gian phát hạt tính bằng giây. |
| [components/animals/animal_health_state.gd](components/animals/animal_health_state.gd) | — | `RefCounted` | 64 | Trạng thái bệnh của một vật nuôi và lịch phát bệnh có thể lưu, khôi phục. Mốc phát bệnh được lấy mẫu một lần để tính nhanh cả khoảng offline dài. |
| [components/animals/animal_needs_component.gd](components/animals/animal_needs_component.gd) | `AnimalNeedsComponent` | `Node` | 126 | Theo dõi độ no và nước của một vật nuôi theo thời gian thực và offline. Mỗi khoảng thời gian được chia tại ranh giới thay đổi thời tiết. **Signals:** `changed`, `time_advanced`. |
| [components/animals/animal_pen.gd](components/animals/animal_pen.gd) | `AnimalPen` | `Node2D` | 78 | Chuồng giới hạn vùng sống, loài và sức chứa, đồng thời sở hữu kho sản phẩm. Mô phỏng offline được tạo khi cần để đồng bộ cả đàn trước các thay đổi. |
| [components/animals/animal_production_component.gd](components/animals/animal_production_component.gd) | `AnimalProductionComponent` | `Node` | 101 | Theo dõi tiến độ và lượng sản phẩm chờ thu của một vật nuôi. Actor cung cấp thời gian đủ điều kiện và quyết định cách chuyển sản phẩm. Phát số lượng sản phẩm vừa hoàn thành. **Signals:** `produced`, `stock_changed`. |
| [components/animals/animal_status_text.gd](components/animals/animal_status_text.gd) | `AnimalStatusText` | `RefCounted` | 76 | Tạo chuỗi trạng thái chỉ đọc cho bảng thông tin và chi tiết bán vật nuôi. Nghỉ, ngủ và sản phẩm đang tồn không tự dừng đồng hồ sản xuất. |
| [components/animals/animal_trough.gd](components/animals/animal_trough.gd) | `AnimalTrough` | `StaticBody2D` | 206 | Máng thức ăn hoặc nước có sức chứa hữu hạn và các vị trí phục vụ có giữ chỗ. **Signals:** `stock_changed`. |
| [components/animals/animal_wander_component.gd](components/animals/animal_wander_component.gd) | `AnimalWanderComponent` | `Node` | 121 | Điều khiển vật nuôi đi lang thang trong chuồng bằng Movement và Animation. Với thủy cầm, component traversal cung cấp đường đi qua môi trường ao. Component di chuyển của actor. |
| [components/animals/management/animal_card.gd](components/animals/management/animal_card.gd) | `AnimalCard` | `PanelContainer` | 117 | Thẻ chỉ đọc hiển thị chân dung, nhu cầu và sản xuất của một vật nuôi. Sprite chân dung chạy độc lập với hoạt ảnh của actor trong thế giới. Vật nuôi được hiển thị. |
| [components/animals/management/pen_board.gd](components/animals/management/pen_board.gd) | `PenBoard` | `StaticBody2D` | 26 | Bảng tương tác mở giao diện quản lý chuồng cho người chơi trong tầm. Chuồng cha được xác định khi node sẵn sàng. |
| [components/animals/management/pen_dashboard.gd](components/animals/management/pen_dashboard.gd) | `PenDashboard` | `TradeMenu` | 187 | Giao diện quản lý chuồng hiển thị danh sách vật nuôi, máng và nâng cấp sức chứa. Bảng tương tác và chuồng đang được xem. |
| [components/animals/management/pen_status.gd](components/animals/management/pen_status.gd) | `PenStatus` | `RefCounted` | 43 | Các truy vấn chỉ đọc phục vụ giao diện quản lý chuồng. Liệt kê vật nuôi còn hợp lệ thuộc chuồng, sắp xếp theo mã ổn định. |
| [components/animals/pen_offline_model.gd](components/animals/pen_offline_model.gd) | `PenOfflineModel` | `RefCounted` | 108 | Mô hình thuần mô phỏng nhu cầu và nguồn cung chung của một chuồng theo thời gian. |
| [components/animals/pen_offline_simulation.gd](components/animals/pen_offline_simulation.gd) | `PenOfflineSimulation` | `RefCounted` | 75 | Cầu nối scene cho mô phỏng offline của cả đàn trong một chuồng. Chụp actor và máng thành dữ liệu thuần, chạy PenOfflineModel rồi áp kết quả trước khi AI ăn uống vật lý tiếp tục. |
| [components/animals/pen_produce_access.gd](components/animals/pen_produce_access.gd) | `PenProduceAccess` | `ShopMerchant` | 67 | Điểm tương tác thu sản phẩm của chuồng qua phím hoặc nhấp chuột. Bộ phân giải tương tác dùng hình tòa nhà để xác định mục tiêu hiển thị. Chuồng sở hữu kho sản phẩm. |
| [components/animals/pen_produce_badge.gd](components/animals/pen_produce_badge.gd) | — | `PanelContainer` | 134 | Bảng trên tòa nhà hiển thị tối đa bốn loại sản phẩm và sức chứa chuồng. Chuồng cung cấp dữ liệu kho. |
| [components/animals/pen_produce_storage.gd](components/animals/pen_produce_storage.gd) | — | `RefCounted` | 80 | Bộ đệm sản phẩm dùng chung với sức chứa hữu hạn. Hệ thống sản xuất xử lý lượng vượt sức chứa. Lấy hàng thất bại giữ hàng lại. Phát khi nội dung bộ đệm thay đổi. **Signals:** `changed`. |
| [components/animals/pen_produce_system.gd](components/animals/pen_produce_system.gd) | — | `RefCounted` | 26 | Gắn điểm thu sản phẩm vào các chuồng và tòa nhà tương ứng trong thế giới. Mỗi chuồng sở hữu bộ đệm sản phẩm và điểm tương tác riêng. |
| [components/animals/pond_critter.gd](components/animals/pond_critter.gd) | — | `Node2D` | 48 | Decorative frogs croak and hop along short, scene-authored routes. |
| [components/animals/pond_pen.gd](components/animals/pond_pen.gd) | `PondPen` | `AnimalPen` | 147 | Chuồng ao có hai lưới đường đi cho vật chỉ đi đất và vật có thể bơi. Ô nước lấy từ TileMap thực, vật cản lấy từ truy vấn vật lý tĩnh. Layer chứa tile nước. Mã nguồn tile nước. |
| [components/animals/trough_interaction_component.gd](components/animals/trough_interaction_component.gd) | `TroughInteractionComponent` | `Node2D` | 219 | Điều phối người chơi nạp thức ăn, nước vào máng tại frame tác động hoạt ảnh. **Signals:** `refill_committed`. |
| [components/animals/upgrades/pen_upgrade_service.gd](components/animals/upgrades/pen_upgrade_service.gd) | `PenUpgradeService` | `RefCounted` | 91 | Điều phối báo giá và giao dịch nâng cấp sức chứa chuồng. Tiền, cấp và sức chứa được cập nhật trước khi phát signal để các bên quan sát thấy trạng thái nhất quán. **Signals:** `save_requested`. |
| [components/animals/upgrades/pen_upgrade_state.gd](components/animals/upgrades/pen_upgrade_state.gd) | `PenUpgradeState` | `RefCounted` | 92 | Theo dõi cấp chuồng, sức chứa và trạng thái giao dịch nâng cấp. Mỗi cấp thêm năm chỗ. **Signals:** `changed`. |
| [components/animals/waterfowl_component.gd](components/animals/waterfowl_component.gd) | `WaterfowlComponent` | `Node` | 185 | Điều hướng vật nuôi trong ao và đưa sản phẩm cần đẻ trên đất vào bờ. Component nối với hệ thống đi lang thang và ánh xạ hoạt ảnh bơi theo vị trí. Vật nuôi được điều khiển. |

### 4.8. Nuôi ong, Thụ phấn & Vườn mật (`components/bees/`) — 11 file

Tổ ong đặt mới/cố định, gán hoa thụ phấn, sản xuất mật theo mẻ và giao diện nhật ký mật.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/bees/apiary_system.gd](components/bees/apiary_system.gd) | `ApiarySystem` | `Node` | 381 | Điều phối tổ ong, nguồn hoa và thưởng thụ phấn theo đồng hồ trang trại. Khoảng mô phỏng được chia tại ranh giới thời tiết, hoa nở và cây chín để xử lý cả tiến trình offline. |
| [components/bees/bee_visual_component.gd](components/bees/bee_visual_component.gd) | `BeeVisualComponent` | `Node2D` | 65 | Hiển thị ong bay quanh tổ hoặc tới nguồn hoa đã chọn. Ong ẩn khi ngoài màn hình hoặc trú mưa; sản xuất dùng đồng hồ trang trại. Số sprite ong trang trí. |
| [components/bees/beehive.gd](components/bees/beehive.gd) | `Beehive` | `StaticBody2D` | 97 | Node tổ ong kết nối trạng thái sản xuất, thụ phấn và hiệu ứng hiển thị. Mã ổn định để lưu tổ. |
| [components/bees/beehive_definition.gd](components/bees/beehive_definition.gd) | `BeehiveDefinition` | `Resource` | 50 | Quy tắc và resource dùng chung của tổ ong; trạng thái từng tổ được lưu riêng. Lượng công việc cần để hoàn thành một mẻ, tính bằng giây cơ sở. Bán kính tác động cơ sở. |
| [components/bees/beehive_placement_component.gd](components/bees/beehive_placement_component.gd) | `BeehivePlacementComponent` | `Node2D` | 80 | Nhận input đặt tổ ong và hiển thị vị trí, phạm vi xem trước. ApiarySystem thực hiện kiểm tra và thay đổi inventory, thế giới. Phát khi thời hạn phản hồi thay đổi. **Signals:** `feedback_changed`. |
| [components/bees/beehive_production_component.gd](components/bees/beehive_production_component.gd) | `BeehiveProductionComponent` | `RefCounted` | 83 | Tích lũy công việc cho tối đa một mẻ mật đang làm hoặc đã sẵn sàng. Nguồn hoa được tính theo công việc đã đóng góp trong mẻ. Quy tắc tốc độ, ngưỡng đặc sản và sản phẩm. |
| [components/bees/beehive_range_display.gd](components/bees/beehive_range_display.gd) | `BeehiveRangeDisplay` | `Node2D` | 31 | Vẽ vùng ảnh hưởng hoặc các ô hoa lân cận để xem trước vị trí tổ ong. Bán kính vùng tròn. |
| [components/bees/honey_garden_system.gd](components/bees/honey_garden_system.gd) | `HoneyGardenSystem` | `Node` | 248 | Điều phối bố cục tổ ong cố định, chuyển đổi vườn cũ, sửa tổ và nhật ký mật. Chuyển đổi chỉ bắt đầu sau khi kiểm tra xong vị trí, các mẻ cũ và sức chứa túi. **Signals:** `changed`. |
| [components/bees/honey_menu.gd](components/bees/honey_menu.gd) | `HoneyMenu` | `TradeMenu` | 170 | Giao diện nhật ký ong, thu mật theo lô và sửa tổ; nội dung có thể cuộn trên màn hình cảm ứng. |
| [components/bees/pollination_assignment.gd](components/bees/pollination_assignment.gd) | — | `RefCounted` | 23 | Chọn tổ ong cho một điểm thụ phấn dựa trên dữ liệu hình học đã cung cấp. Hàm thuần không truy cập scene, đồng hồ, inventory hoặc phần vẽ. |
| [components/bees/pollination_component.gd](components/bees/pollination_component.gd) | `PollinationComponent` | `RefCounted` | 45 | Chọn nguồn hoa đại diện từ các nguồn đã được phân cho một tổ. Ưu tiên hệ số mật, sau đó số lượng, khoảng cách và mã nguồn. |

### 4.9. Vật phẩm tăng cường & Chăm sóc (`components/boosters/`) — 2 file

Tương tác và dịch vụ áp dụng thuốc, phân bón, thuốc bổ cho cây trồng và vật nuôi.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/boosters/booster_interaction_component.gd](components/boosters/booster_interaction_component.gd) | `BoosterInteractionComponent` | `Node2D` | 163 | Xử lý lựa chọn, mục tiêu và phản hồi khi người chơi dùng vật phẩm chăm sóc cây hoặc vật nuôi. **Signals:** `feedback_changed`. |
| [components/boosters/booster_service.gd](components/boosters/booster_service.gd) | `BoosterService` | `RefCounted` | 53 | Áp dụng vật phẩm tăng cường cho cây hoặc vật nuôi và chỉ tiêu vật phẩm khi thành công. Đồng bộ vật nuôi trước khi dùng thuốc để hiệu ứng không tính ngược vào thời gian ngoại tuyến. |

### 4.10. Nấu ăn & Bếp (`components/cooking/`) — 3 file

Hàng đợi nấu ăn theo trang trại, thương nhân đầu bếp và giao diện nhà bếp.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/cooking/chef_cooking.gd](components/cooking/chef_cooking.gd) | `ChefCooking` | `RefCounted` | 141 | Hàng đợi nấu tuần tự thuộc trang trại, độc lập scene đầu bếp và giao diện. Món hoàn thành chờ nhận vẫn chiếm sức chứa cho đến khi được chuyển vào túi. **Signals:** `batch_completed`, `changed`, `crafted`. |
| [components/cooking/chef_merchant.gd](components/cooking/chef_merchant.gd) | `ChefMerchant` | `ShopMerchant` | 93 | Điểm tương tác đầu bếp dùng cơ chế merchant để mở menu nấu ăn. Hiển thị trạng thái hàng đợi và món sẵn sàng phía trên nhân vật. Khung trạng thái nấu. |
| [components/cooking/cooking_menu.gd](components/cooking/cooking_menu.gd) | `CookingMenu` | `TradeMenu` | 289 | Giao diện nhà bếp khai báo trong scene; các lệnh sử dụng hàng đợi chế biến của trang trại. |

### 4.11. Vườn hoa & Chậu hoa (`components/flowers/`) — 4 file

Vườn hoa bốn khối 5×4, chậu hoa cố định, tương tác trồng/tưới/thu hoạch và hiển thị 2 lớp.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/flowers/flower_garden.gd](components/flowers/flower_garden.gd) | `FlowerGarden` | `Node2D` | 221 | Quản lý các chậu hoa được đặt sẵn, lịch sinh trưởng và dữ liệu lưu của vườn. Các cây từ bố cục cũ không có ô tương ứng được giữ trong hàng đợi khôi phục. |
| [components/flowers/flower_interaction.gd](components/flowers/flower_interaction.gd) | `FlowerInteraction` | `Node2D` | 137 | Điều phối trồng, tưới và thu hoa chậu qua trạng thái công cụ của người chơi. Chốt mục tiêu khi bắt đầu thao tác và chỉ thực hiện một lần tại frame tác động. **Signals:** `harvest_yielded`. |
| [components/flowers/flower_pot.gd](components/flowers/flower_pot.gd) | `FlowerPot` | `StaticBody2D` | 239 | Chậu hoa cố định lưu trạng thái gieo, tưới, lớn và thu hoạch. Đồng hồ sinh trưởng bắt đầu từ lần tưới đầu tiên. **Signals:** `changed`, `harvest_yielded`. |
| [components/flowers/flower_pot_visual.gd](components/flowers/flower_pot_visual.gd) | `FlowerPotVisual` | `Node2D` | 77 | Hiển thị hai lớp chậu và cây hoa, giữ các biến đổi vị trí do scene và editor quản lý. |

### 4.12. Cỏ GPU & Thảm thực vật (`components/grass/` & `resources/grass/`) — 14 file

Chuyển đổi cỏ TileMap sang GPU MultiMesh theo chunk, dữ liệu tương tác actor và lớp cỏ phủ đất chưa mở.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/grass/decor_foliage_materials.gd](components/grass/decor_foliage_materials.gd) | — | `RefCounted` | 149 | Gắn shader gió và tương tác cho sprite, tile cây cỏ trang trí phù hợp. Material được chia sẻ theo vùng atlas; vị trí và thứ tự vẽ gốc được giữ. Shader chuyển động cây cỏ. |
| [components/grass/farm_grass_field.gd](components/grass/farm_grass_field.gd) | `FarmGrassField` | `GrassChunkField` | 165 | Gắn bộ vẽ chunk cỏ GPU vào thế giới trang trại. Kiểm tra tài nguyên và ngân sách trước khi thay các ô gốc. |
| [components/grass/grass_chunk_field.gd](components/grass/grass_chunk_field.gd) | `GrassChunkField` | `Node2D` | 173 | Điều phối chunk cỏ, cache GPU và dữ liệu tương tác actor dùng chung. Chỉ chọn các chunk trong vùng camera và vùng dự trữ, không cập nhật từng bụi cỏ. Shader cỏ mặc định. |
| [components/grass/grass_chunk_index.gd](components/grass/grass_chunk_index.gd) | `GrassChunkIndex` | `RefCounted` | 65 | Chỉ mục CPU chia các instance cỏ thành chunk và nhóm theo thứ tự vẽ. Được dựng lại khi dữ liệu hoặc transform đổi, phục vụ tra cứu vùng nhìn thấy. |
| [components/grass/grass_chunk_renderer.gd](components/grass/grass_chunk_renderer.gd) | `GrassChunkRenderer` | `RefCounted` | 127 | Cache GPU giới hạn cho các chunk cỏ trong và quanh vùng nhìn. |
| [components/grass/grass_field.gd](components/grass/grass_field.gd) | `GrassField` | `Node2D` | 83 | Field thử nghiệm vẽ một batch cỏ GPU từ mẫu tĩnh. Mỗi bụi không có callback riêng; field này không chia chunk hoặc nhận actor. Shader cỏ mặc định. |
| [components/grass/grass_interaction_feed.gd](components/grass/grass_interaction_feed.gd) | `GrassInteractionFeed` | `RefCounted` | 179 | Theo dõi actor bằng tham chiếu yếu và tải chuyển động lên shader cỏ. Một registry dùng chung cho field thay vì gắn xử lý vào từng bụi cỏ. Số actor tối đa trong dữ liệu shader. |
| [components/grass/grass_poc_renderer.gd](components/grass/grass_poc_renderer.gd) | `GrassPocRenderer` | `RefCounted` | 66 | Tạo một batch MultiMesh cỏ và CanvasItem từ danh sách mẫu. Phân chunk và thứ tự Y-sort do GrassChunkRenderer và GrassChunkIndex quản lý. RID CanvasItem được cấp phát. |
| [components/grass/grass_source_catalog.gd](components/grass/grass_source_catalog.gd) | `GrassSourceCatalog` | `RefCounted` | 37 | Catalog cỏ được dựng từ dữ liệu đã bake và atlas khung hình. Dữ liệu các loại cỏ. |
| [components/grass/grass_source_transfer.gd](components/grass/grass_source_transfer.gd) | `GrassSourceTransfer` | `RefCounted` | 164 | Chuyển các ô cỏ phù hợp từ TileMapLayer sang mẫu cho bộ vẽ GPU. Chỉ xóa ô đã kiểm tra chính xác; ô chồng với nội dung cùng hàng được giữ trong TileMap để bảo toàn thứ tự vẽ. |
| [components/grass/grass_tile_materials.gd](components/grass/grass_tile_materials.gd) | `GrassTileMaterials` | `RefCounted` | 71 | Gắn shader vào các tile cỏ giữ lại trong TileMap để bảo toàn thứ tự vẽ. TileSet được sao chép cục bộ và material được dùng chung theo loại tile. Shader biến dạng cỏ trong TileMap. |
| [components/grass/land_grass_cover.gd](components/grass/land_grass_cover.gd) | `LandGrassCover` | `RefCounted` | 115 | Vẽ lớp cỏ phủ đất chưa mở và phần đang mở bằng bốn CanvasItem dùng chung material. Chuyển động gió và actor được xử lý trong shader. Shader tile cỏ. |
| [resources/grass/farm_grass_data.gd](resources/grass/farm_grass_data.gd) | — | `RefCounted` | 2407 | Danh mục cỏ trang trại được tạo tự động từ artwork gốc. Script build_farm_grass_assets.gd tạo lại dữ liệu này. Các loại cỏ cùng tọa độ nguồn, khung hình và thông tin hiển thị. |
| [resources/grass/grass_catalog_data.gd](resources/grass/grass_catalog_data.gd) | — | `RefCounted` | 1141 | Danh mục dữ liệu khung hình cỏ được tạo bởi scripts/grass/build_grass_assets.gd. Đây là dữ liệu sinh tự động; các thay đổi thủ công sẽ bị ghi đè khi tạo lại. |

### 4.13. Mở rộng đất (`components/land/`) — 3 file

Trạng thái sở hữu các khối đất theo thứ tự zíc zắc, trình bày ranh giới và hộp thoại mua đất.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/land/land_expansion_component.gd](components/land/land_expansion_component.gd) | `LandExpansionComponent` | `Node2D` | 136 | Trình bày vùng đất mở rộng và tương tác mua; trạng thái sở hữu và giá nằm trong LandExpansionState. |
| [components/land/land_expansion_state.gd](components/land/land_expansion_state.gd) | `LandExpansionState` | `RefCounted` | 140 | Quản lý mở rộng đất theo từng khối có đường đi phân cách. Các khối mở theo thứ tự zíc zắc từ góc trên bên phải. **Signals:** `changed`. |
| [components/land/land_purchase_ui.gd](components/land/land_purchase_ui.gd) | `LandPurchaseUI` | `TradeMenu` | 102 | Hộp thoại xác nhận mua đất sử dụng vòng đời menu giao dịch chung. |

### 4.14. Cảnh quan, Động vật hoang dã & NPC phụ (`components/landscape/` & liên quan) — 10 file

Bướm, chim sẻ, động vật bờ sông, cổng tự động và hành vi/thoại NPC trang trí.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/automatic_gate.gd](components/automatic_gate.gd) | — | `StaticBody2D` | 49 | Tự mở cổng khi người chơi đến gần và đóng khi người chơi rời xa. Hai khoảng cách mở và đóng riêng giúp tránh đổi trạng thái liên tục ở rìa. Khoảng cách mở cổng. |
| [components/landscape/ambient_flutter.gd](components/landscape/ambient_flutter.gd) | — | `AnimatedSprite2D` | 93 | Hiệu ứng bướm bay cong giữa các điểm hoa và lơ lửng khi dừng. Các độ lệch và giới hạn nằm trong tọa độ node cha. Bán kính giới hạn theo hai trục quanh vị trí ban đầu. |
| [components/landscape/ambient_ground_critter.gd](components/landscape/ambient_ground_critter.gd) | — | `Node2D` | 52 | Decorative animals travel between scene-authored points and rest at each end. |
| [components/landscape/butterfly_roamer.gd](components/landscape/butterfly_roamer.gd) | — | `res://components/landscape/ambient_flutter.gd` | 102 | Bướm trang trí bay khắp vùng và thỉnh thoảng ghé vườn hoa. Thời gian ghé và chờ được tính theo giây gameplay đang chạy. Trạng thái bay tự do, ghé vườn hoặc rời vườn. |
| [components/landscape/butterfly_swarm.gd](components/landscape/butterfly_swarm.gd) | — | `Node2D` | 54 | Tạo đàn bướm trang trí với số lượng cố định khi scene sẵn sàng. Đàn không dùng vật lý, điều hướng gameplay hoặc dữ liệu lưu. Script của từng con bướm. |
| [components/landscape/outer_shore_wildlife.gd](components/landscape/outer_shore_wildlife.gd) | — | `Node2D` | 232 | Các cụm động vật hoang dã dọc sông phía tây và hồ phía nam. Tuyến bơi nằm trên nước; capybara, ếch và thiên nga trên bờ dùng tuyến đất khô. |
| [components/landscape/shore_swimmer.gd](components/landscape/shore_swimmer.gd) | — | `Node2D` | 37 | Wildlife bơi chậm theo đoạn nước đã kiểm tra, nghỉ giữa hai lượt. |
| [components/landscape/sparrow_perch.gd](components/landscape/sparrow_perch.gd) | — | `AnimatedSprite2D` | 66 | A yard bird rests on authored perches and flies away from an approaching player. |
| [components/npc_ambient_behaviour.gd](components/npc_ambient_behaviour.gd) | `NpcAmbientBehaviour` | `Node` | 105 | Đi dạo quanh điểm nghỉ; dừng và nhìn người chơi trong ba ô. Chủ gọi step_attention/step_roam từ physics để worker vẫn ưu tiên công việc. |
| [components/npc_chatter_lines.gd](components/npc_chatter_lines.gd) | — | `RefCounted` | 89 | Short, localized speech for each town and farm role. |

### 4.15. Mục tiêu, Hướng dẫn & Nội dung khởi đầu (`components/objectives/` & `components/onboarding/`) — 9 file

Chuỗi mục tiêu tiến độ nhận thưởng xu, hướng dẫn theo chủ đề và hỗ trợ hạt giống khởi đầu.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/objectives/objective_progress.gd](components/objectives/objective_progress.gd) | `ObjectiveProgress` | `RefCounted` | 141 | Tiến độ mục tiêu tuần tự và nhận thưởng xu, độc lập scene và giao diện. Chỉ mục tiêu chưa nhận thưởng đầu tiên được ghi tiến độ. Phát khi tiến độ hoặc lựa chọn hiển thị thay đổi. **Signals:** `changed`, `restored`. |
| [components/objectives/objective_tracker.gd](components/objectives/objective_tracker.gd) | `ObjectiveTracker` | `Node` | 55 | Kết nối các sự kiện gameplay của thế giới với ObjectiveProgress. Tiến độ được ghi từ sự kiện đã commit và truy vấn trạng thái, không suy ra từ thay đổi inventory. |
| [components/objectives/objective_ui.gd](components/objectives/objective_ui.gd) | `ObjectiveUI` | `CanvasLayer` | 319 | HUD và menu mục tiêu cập nhật theo mô hình tiến độ, phối hợp khóa menu dùng chung. **Signals:** `help_requested`. |
| [components/onboarding/guide_content.gd](components/onboarding/guide_content.gd) | `GuideContent` | `RefCounted` | 56 | Nội dung trợ giúp có thể dịch, liên kết với mã mục tiêu hiện có. Các chủ đề được hiển thị trong giao diện trợ giúp. |
| [components/onboarding/help_ui.gd](components/onboarding/help_ui.gd) | `HelpUI` | `TradeMenu` | 176 | Menu hướng dẫn người chơi, hiển thị các chủ đề và hỗ trợ khởi đầu. |
| [components/onboarding/starter_support.gd](components/onboarding/starter_support.gd) | `StarterSupport` | `RefCounted` | 52 | Kiểm tra và cấp một hạt giống hỗ trợ một lần cho profile gặp khó khăn. |
| [components/onboarding/tutorial_hints.gd](components/onboarding/tutorial_hints.gd) | `TutorialHints` | `Node` | 77 | Hiển thị gợi ý hướng dẫn ngắn tùy chọn; nội dung đầy đủ nằm trong menu trợ giúp. |
| [components/onboarding/tutorial_progress.gd](components/onboarding/tutorial_progress.gd) | `TutorialProgress` | `RefCounted` | 65 | Lưu tùy chọn hiển thị hướng dẫn và việc đã dùng hỗ trợ khởi đầu. Tiến độ hoàn thành nhiệm vụ gameplay thuộc ObjectiveProgress. Phát khi dữ liệu hướng dẫn thay đổi. **Signals:** `changed`. |
| [components/starter_content.gd](components/starter_content.gd) | `StarterContent` | `RefCounted` | 63 | Điều phối trạng thái nội dung khởi đầu và mở vườn hoa một lần trong runtime. Các preview được thiết kế trong editor được giữ riêng khỏi khởi tạo game. |

### 4.16. Đơn hàng (`components/orders/`) — 4 file

Bảng đơn hàng 3 ô xoay vòng xác định, kiểm tra nguồn sản phẩm khả dụng và giao hàng.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/orders/order_availability.gd](components/orders/order_availability.gd) | `OrderAvailability` | `RefCounted` | 42 | Kiểm tra thế giới có nguồn tạo mọi sản phẩm được yêu cầu bởi đơn hàng. Thế giới chứa cửa hàng, chuồng, đất và vườn hoa. |
| [components/orders/order_board.gd](components/orders/order_board.gd) | `OrderBoard` | `StaticBody2D` | 46 | Bảng đơn hàng tương tác bằng phím, nhấp hoặc cảm ứng qua bộ tương tác chung. Thế giới cung cấp túi, ví và nguồn sản phẩm. |
| [components/orders/order_service.gd](components/orders/order_service.gd) | `OrderService` | `RefCounted` | 181 | Quản lý ba ô đơn hàng xoay vòng xác định và giao hàng toàn bộ. Đơn không tự đổi theo thời gian hoặc khi mô phỏng offline. Phát sau khi các ô đơn hoặc dữ liệu hoàn thành thay đổi. **Signals:** `changed`. |
| [components/orders/order_ui.gd](components/orders/order_ui.gd) | `OrderUI` | `TradeMenu` | 289 | Bảng đơn hàng khai báo trong scene; giao dịch giữ nguyên kế hoạch số lượng và chất lượng đã báo giá. |

### 4.17. Kho trang trại (`components/storage/`) — 5 file

Kho nông sản, kho vật tư, bộ chọn hạt từ kho, cửa mở kho và đồng bộ hai chiều với túi đồ.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/storage/farm_seed_picker.gd](components/storage/farm_seed_picker.gd) | `FarmSeedPicker` | `TradeMenu` | 186 | Giao diện chọn hạt từ kho, độc lập với sáu ô thanh công cụ vật lý của người chơi. |
| [components/storage/farm_storage_access.gd](components/storage/farm_storage_access.gd) | `FarmStorageAccess` | `ShopMerchant` | 62 | Điểm tương tác vô hình mở kho tại cửa tòa nhà. Tòa nhà cha sở hữu hình ảnh và va chạm; vùng cửa kiểm tra chân người chơi. Mã kho được mở bởi cửa này. |
| [components/storage/farm_storage_menu.gd](components/storage/farm_storage_menu.gd) | `FarmStorageMenu` | `TradeMenu` | 289 | Giao diện kho dùng mã vật phẩm ổn định; mọi thay đổi kho thông qua FarmStorageService. |
| [components/storage/farm_storage_service.gd](components/storage/farm_storage_service.gd) | `FarmStorageService` | `Node` | 270 | Quản lý kho nông sản và kho vật tư của thế giới. Các lần chuyển chuẩn bị dữ liệu cả hai phía trước khi phát signal; nếu không ghi được đích, nguồn được khôi phục từ bản chụp. **Signals:** `changed`. |
| [components/storage/farm_storage_slot.gd](components/storage/farm_storage_slot.gd) | `FarmStorageSlot` | `Button` | 57 | Ô giao diện hiển thị vật phẩm, số lượng và chất lượng; dịch vụ kho thực hiện chuyển vật phẩm. |

### 4.18. Nâng cấp công cụ (`components/tools/`) — 5 file

Trạng thái cấp/phạm vi công cụ (tối đa 6×6), chính sách vùng thao tác, thanh chọn phạm vi và giao dịch nâng cấp.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/tools/farming_area_policy.gd](components/tools/farming_area_policy.gd) | `FarmingAreaPolicy` | `RefCounted` | 39 | Tính cùng vùng thao tác và điều kiện ô cho xem trước và lúc công cụ tác động. Ánh xạ hành động sang mã công cụ quyết định kích thước vùng. |
| [components/tools/tool_range_ui.gd](components/tools/tool_range_ui.gd) | `ToolRangeUI` | `CanvasLayer` | 65 | Bộ chọn phạm vi công cụ dùng chung cho chuột và cảm ứng, dựa trên cấp nâng cấp và chính sách thao tác. |
| [components/tools/tool_upgrade_service.gd](components/tools/tool_upgrade_service.gd) | `ToolUpgradeService` | `RefCounted` | 115 | Thực hiện giao dịch nâng cấp công cụ giữa kho, ví và trạng thái nâng cấp trước khi thông báo người quan sát. **Signals:** `purchased`. |
| [components/tools/tool_upgrade_shop_view.gd](components/tools/tool_upgrade_shop_view.gd) | `ToolUpgradeShopView` | `RefCounted` | 82 | Thành phần giao diện nâng cấp công cụ tái sử dụng; dịch vụ nâng cấp chịu trách nhiệm giao dịch. |
| [components/tools/tool_upgrade_state.gd](components/tools/tool_upgrade_state.gd) | `ToolUpgradeState` | `RefCounted` | 94 | Cấp và kích thước vùng đang chọn của công cụ người chơi trong profile. Trạng thái này độc lập với vật phẩm trong túi và nâng cấp công nhân. **Signals:** `changed`. |

### 4.19. Cây lâu năm, Ghép cành & Mở rộng khu cây (`components/trees/`) — 15 file

Cây ăn quả (ghép nhánh) và cây lấy gỗ (chặt/mọc lại/bán gỗ), nâng cấp ô trồng cây 17×9.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/trees/farmer_chop_frames.gd](components/trees/farmer_chop_frames.gd) | — | `RefCounted` | 53 | Ghép hoạt ảnh chặt rìu cho trang phục Farmer Bob từ các lớp ảnh hiện có. Kết quả được cache và tạo từ bản sao SpriteFrames nguồn. Đường dẫn bộ frame Farmer Bob được hỗ trợ. |
| [components/trees/fruit_tree.gd](components/trees/fruit_tree.gd) | `FruitTree` | `PerennialTree` | 126 | Cây ăn quả lâu năm, cần được tưới để bắt đầu lớn và tạo quả theo chu kỳ. Hướng ghép đang chờ được áp dụng sau khi thu mẻ hiện tại. |
| [components/trees/graft_menu.gd](components/trees/graft_menu.gd) | `GraftMenu` | `TradeMenu` | 268 | Giao diện so sánh hướng ghép cây ăn quả và xác nhận báo giá theo revision. Thế giới cung cấp dịch vụ ghép và inventory. |
| [components/trees/graft_service.gd](components/trees/graft_service.gd) | `GraftService` | `RefCounted` | 109 | Điều phối chọn hướng ghép và thu hoạch thủ công cho cây ăn quả. Chốt thời gian công nhân trước khi thay đổi hoặc thu hoạch cây. Phát khi lựa chọn ghép hoặc thu hoạch được xử lý. **Signals:** `changed`. |
| [components/trees/perennial_tree.gd](components/trees/perennial_tree.gd) | `PerennialTree` | `StaticBody2D` | 155 | Lớp cơ sở cây lâu năm dùng các mốc thời gian làm trạng thái sinh trưởng; tween chỉ thay đổi hình ảnh. |
| [components/trees/timber_tree.gd](components/trees/timber_tree.gd) | `TimberTree` | `PerennialTree` | 145 | Cây lấy gỗ có thể chặt thành gốc, mọc lại hoặc bị đào bỏ. Vật phẩm không vừa túi được thả xuống thế giới thông qua plantation. Số nhát đã chặt trong chu kỳ hiện tại. |
| [components/trees/tree_interaction.gd](components/trees/tree_interaction.gd) | `TreeInteraction` | `Node` | 149 | Điều phối tương tác với cây lâu năm; hái quả ngay còn công cụ chốt mục tiêu tới khung hình tác động. |
| [components/trees/tree_plantation.gd](components/trees/tree_plantation.gd) | `TreePlantation` | `Node` | 251 | Quản lý vùng trồng cây ăn quả, cây gỗ và vòng đời các cây trong thế giới. Ô lưu ổn định được ánh xạ sang các hàng hiển thị so le. **Signals:** `harvest_yielded`. |
| [components/trees/upgrades/tree_plot_board.gd](components/trees/upgrades/tree_plot_board.gd) | `TreePlotBoard` | `StaticBody2D` | 40 | Bảng tương tác mở giao diện mở rộng khu trồng cây theo loại. Thế giới sở hữu bảng. |
| [components/trees/upgrades/tree_plot_display.gd](components/trees/upgrades/tree_plot_display.gd) | `TreePlotDisplay` | `Node2D` | 29 | Vẽ dấu ô khu cây trên đất theo đúng tọa độ trồng so le. Màu và biểu tượng thể hiện ô đã mở hoặc còn khóa. Plantation cung cấp tọa độ và trạng thái nâng cấp. |
| [components/trees/upgrades/tree_plot_menu.gd](components/trees/upgrades/tree_plot_menu.gd) | `TreePlotMenu` | `TradeMenu` | 114 | Giao diện xem sức chứa và mua mở rộng khu trồng cây. Báo giá được làm mới từ dịch vụ, còn thao tác mua kiểm tra lại giá và cấp. Bảng mở giao diện và xác định loại khu cây. |
| [components/trees/upgrades/tree_plot_preview.gd](components/trees/upgrades/tree_plot_preview.gd) | `TreePlotPreview` | `Control` | 38 | Bản xem trước chỉ đọc của 17 cột và 9 hàng ô trồng cây. Màu phân biệt ô mở, ô khóa và hình cây đang có. Thế giới cung cấp cây đã trồng. |
| [components/trees/upgrades/tree_plot_upgrade_service.gd](components/trees/upgrades/tree_plot_upgrade_service.gd) | `TreePlotUpgradeService` | `RefCounted` | 76 | Báo giá và mua mở rộng khu trồng cây ăn quả hoặc cây lấy gỗ. Tiền và cấp được cập nhật trước khi phát signal; tiền được hoàn lại nếu không thể ghi cấp sau khi trừ tiền. **Signals:** `save_requested`. |
| [components/trees/upgrades/tree_plot_upgrade_state.gd](components/trees/upgrades/tree_plot_upgrade_state.gd) | `TreePlotUpgradeState` | `RefCounted` | 101 | Lưu cấp mở rộng riêng cho khu cây ăn quả và cây lấy gỗ. Cấp quyết định số cột được dùng và sức chứa, mỗi cấp thêm chín ô. **Signals:** `changed`. |
| [components/trees/wood_market.gd](components/trees/wood_market.gd) | `WoodMarket` | `RefCounted` | 56 | Theo dõi hạn mức mua gỗ hằng ngày dùng chung trong profile. Báo giá chỉ đọc; giao dịch thành công mới ghi lượng đã mua. Mã vật phẩm gỗ. |

### 4.20. Thời tiết & Ngày đêm (`components/weather/`) — 5 file

Lịch thời tiết xác định theo ngày, hiệu ứng mưa/mây/gió, chu kỳ sáng tối và HUD xem thử debug.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/weather/day_night_component.gd](components/weather/day_night_component.gd) | `DayNightComponent` | `Node2D` | 98 | Điều chỉnh màu môi trường, đèn và đom đóm theo thời gian trong ngày. Màu được áp dụng cho thế giới; HUD trên CanvasLayer giữ màu riêng. Thế giới cung cấp vị trí đèn và vườn hoa. |
| [components/weather/weather_effects.gd](components/weather/weather_effects.gd) | `WeatherEffects` | `Node2D` | 154 | Vẽ hiệu ứng mưa, bóng mây và gió, đồng thời điều khiển âm thanh gió. Vị trí hiệu ứng được tính trong tọa độ thế giới; chỉ các ô nhìn thấy được vẽ. Texture giọt mưa. |
| [components/weather/weather_hud.gd](components/weather/weather_hud.gd) | `WeatherHUD` | `CanvasLayer` | 174 | HUD hiển thị đồng hồ và công cụ xem thử thời gian, thời tiết trong bản debug. Bộ quản lý cung cấp thời gian và trạng thái thời tiết. |
| [components/weather/weather_manager.gd](components/weather/weather_manager.gd) | `WeatherManager` | `Node` | 123 | Điều phối thời tiết của trang trại và tác động của nó theo thời gian mô phỏng. Hiệu ứng chuyển màu chỉ thay đổi hiển thị; thời gian mô phỏng do đồng hồ quản lý. **Signals:** `weather_changed`. |
| [components/weather/weather_schedule.gd](components/weather/weather_schedule.gd) | `WeatherSchedule` | `RefCounted` | 76 | Tính thời tiết theo ngày và các lần thay đổi thủ công có mốc thời gian. Ngày thời tiết bắt đầu lúc 06:00 theo múi giờ UTC+7. |

### 4.21. Công nhân thuê & Tự động hóa (`components/workers/`) — 17 file

Điều phối công nhân theo dòng thời gian sự kiện (online/offline), tìm đường chung theo ngân sách frame, chính sách ruộng/vùng, thuê và nâng cấp.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/workers/crop_automation_state.gd](components/workers/crop_automation_state.gd) | `CropAutomationState` | `RefCounted` | 160 | Cấu hình tự động trồng và lịch sử ô của công nhân, được lưu dưới dạng dữ liệu cơ bản. Ô đã chuẩn bị được gắn với công nhân để tiếp tục giữa các bước làm đất và gieo. |
| [components/workers/crop_worker_policy.gd](components/workers/crop_worker_policy.gd) | `CropWorkerPolicy` | `RefCounted` | 220 | Tìm và thực hiện công việc làm đất, gieo và bón phân cho công nhân. Cache địa hình giới hạn trong vùng mở; tìm kiếm có thể nhường khi hết deadline và tiếp tục ở lần lập lịch sau. |
| [components/workers/upgrades/worker_upgrade_service.gd](components/workers/upgrades/worker_upgrade_service.gd) | `WorkerUpgradeService` | `RefCounted` | 64 | Báo giá và mua nâng cấp công nhân bằng xu. Trước khi thanh toán, dịch vụ chốt mô phỏng và kiểm tra lại báo giá vì việc chốt có thể trả lương hoặc kích hoạt callback làm thay đổi tr… **Signals:** `purchased`. |
| [components/workers/upgrades/worker_upgrade_state.gd](components/workers/upgrades/worker_upgrade_state.gd) | `WorkerUpgradeState` | `RefCounted` | 34 | Cấp nâng cấp công nhân thuộc profile, độc lập với việc thuê và công cụ người chơi. Các hướng nâng cấp được lưu. |
| [components/workers/upgrades/worker_upgrade_view.gd](components/workers/upgrades/worker_upgrade_view.gd) | `WorkerUpgradeView` | `VBoxContainer` | 75 | Giao diện nâng cấp đội nhân công; các thay đổi được gửi qua dịch vụ mua nâng cấp. |
| [components/workers/worker_actor.gd](components/workers/worker_actor.gd) | `WorkerActor` | `CharacterBody2D` | 108 | Actor vật lý của công nhân với component di chuyển, hoạt ảnh và hành vi. Công nhân được thuê dùng WorkerService để quản lý vai trò, giỏ và dòng thời gian công việc online/offline. |
| [components/workers/worker_area_policy.gd](components/workers/worker_area_policy.gd) | `WorkerAreaPolicy` | `RefCounted` | 107 | Lập kế hoạch thao tác nhiều ô cho công nhân theo cấp công cụ. |
| [components/workers/worker_behaviour_component.gd](components/workers/worker_behaviour_component.gd) | `WorkerBehaviourComponent` | `Node` | 300 | Điều khiển actor theo công việc từ WorkerService hoặc tuần tra độc lập. |
| [components/workers/worker_board.gd](components/workers/worker_board.gd) | `WorkerBoard` | `ShopMerchant` | 49 | Điểm tương tác mở bảng quản lý nhân công theo vai trò hoặc theo một nhân công cụ thể. |
| [components/workers/worker_care_action.gd](components/workers/worker_care_action.gd) | — | `Node2D` | 39 | Vẽ hoạt ảnh dụng cụ chăm sóc dạng pixel cho công nhân. Đây là hiệu ứng trình bày; commit công việc và tiêu vật tư do hệ thống khác xử lý. Mã hành động đang hiển thị. |
| [components/workers/worker_menu.gd](components/workers/worker_menu.gd) | `WorkerMenu` | `TradeMenu` | 535 | Giao diện quản lý nhân công theo vai trò, gửi lệnh tới WorkerService thay vì sửa actor trực tiếp. |
| [components/workers/worker_navigation.gd](components/workers/worker_navigation.gd) | `WorkerNavigation` | `PlayerNavigationComponent` | 98 | Điều hướng riêng cho công nhân thông qua WorkerNavigationSystem. Hỗ trợ đích chính xác hoặc phạm vi tương tác, kiểm tra waypoint và lập lại đường khi đoạn đường bị chặn. |
| [components/workers/worker_navigation_system.gd](components/workers/worker_navigation_system.gd) | `WorkerNavigationSystem` | `Node` | 330 | Lập đường đi dùng chung cho công nhân với cache ô và cạnh theo hình va chạm. |
| [components/workers/worker_role.gd](components/workers/worker_role.gd) | `WorkerRole` | `RefCounted` | 66 | Quy tắc thuần cho vai trò, tiền công và lựa chọn công việc công nhân. Ứng viên được chọn theo độ ưu tiên, khoảng cách rồi mã mục tiêu ổn định. Các vai trò đang hỗ trợ. |
| [components/workers/worker_scheduler.gd](components/workers/worker_scheduler.gd) | `WorkerScheduler` | `RefCounted` | 182 | Tiến dòng thời gian công nhân theo sự kiện với ngân sách xử lý mỗi frame. Bộ lập lịch lưu vị trí dừng để tiếp tục cùng sự kiện và công nhân ở lần gọi sau. |
| [components/workers/worker_service.gd](components/workers/worker_service.gd) | `WorkerService` | `Node` | 714 | Điều phối nhân công trên dòng thời gian sự kiện chung cho mọi vai trò. Quản lý hồ sơ, nhiệm vụ đặt trước và mô phỏng trực tuyến lẫn ngoại tuyến. **Signals:** `wage_paid`, `changed`, `catch_up_progress`. |
| [components/workers/worker_world_bridge.gd](components/workers/worker_world_bridge.gd) | `WorkerWorldBridge` | `RefCounted` | 638 | Cầu nối bộ lập lịch nhân công với thế giới, kho, chuồng và cây trồng. Nhiệm vụ lưu dữ liệu nguyên thủy; bridge tra node và thực hiện thay đổi khi đến thời điểm. **Signals:** `action_presented`. |

### 4.22. Bảng điều khiển Debug (`components/debug/`) — 3 file

Console debug mở bằng `F1` và registry lệnh tường minh tác động lên thế giới trang trại.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [components/debug/debug_command_registry.gd](components/debug/debug_command_registry.gd) | `DebugCommandRegistry` | `RefCounted` | 68 | Danh sách lệnh debug được đăng ký tường minh, không thực thi biểu thức hoặc đường dẫn script tùy ý. |
| [components/debug/debug_console.gd](components/debug/debug_console.gd) | `FarmDebugConsole` | `CanvasLayer` | 140 | Bảng điều khiển debug mở bằng F1, tạm dừng game trong khi giao diện vẫn nhận đầu vào. |
| [components/debug/farm_debug_commands.gd](components/debug/farm_debug_commands.gd) | `FarmDebugCommands` | `RefCounted` | 440 | Đăng ký và thực thi lệnh debug tác động lên thế giới trang trại. Kết quả dùng từ điển thành công hoặc lỗi để bảng điều khiển hiển thị. **Signals:** `clear_requested`, `perf_changed`. |

### 4.23. Lưu trữ, Hồ sơ & Migration Schema (`persistence/`) — 17 file

Hệ thống lưu JSON cục bộ có phiên bản (`SaveSchema.VERSION = 43`), migration tuần tự, catalog tra cứu mã ổn định và đồng bộ snapshot world.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [persistence/economy_save_schema.gd](persistence/economy_save_schema.gd) | `EconomySaveSchema` | `RefCounted` | 43 | Chuyển dữ liệu kinh tế từ phiên bản 15 sang 16. Bảo toàn đơn đã phát hành, các mốc thời gian và lượng thức ăn được giữ lại. |
| [persistence/farm_storage_save_schema.gd](persistence/farm_storage_save_schema.gd) | `FarmStorageSaveSchema` | `RefCounted` | 45 | Tạo và kiểm tra dữ liệu lưu của kho nông sản và kho vật tư. Các định nghĩa kho được hỗ trợ, ánh xạ theo mã ổn định. |
| [persistence/game_profiles.gd](persistence/game_profiles.gd) | `GameProfiles` | `RefCounted` | 117 | Quản lý chỉ mục profile và thông tin tóm tắt để chọn trang trại. Kiểm tra toàn bộ dữ liệu game được thực hiện bởi LocalSaveRepository. Thư mục chứa chỉ mục và các file profile. |
| [persistence/local_save_repository.gd](persistence/local_save_repository.gd) | `LocalSaveRepository` | `SaveRepository` | 252 | Backend lưu profile bằng JSON trên filesystem cục bộ. File tạm được kiểm tra trước khi thay file chính, bản chính hợp lệ được xoay thành backup và revision giúp phát hiện xung đột. |
| [persistence/objective_save_schema.gd](persistence/objective_save_schema.gd) | `ObjectiveSaveSchema` | `RefCounted` | 39 | Tạo và kiểm tra tiến độ mục tiêu theo thứ tự trong catalog. Tạo một dòng tiến độ bằng 0 và chưa nhận thưởng cho mỗi mục tiêu. |
| [persistence/order_save_schema.gd](persistence/order_save_schema.gd) | `OrderSaveSchema` | `RefCounted` | 32 | Tạo và kiểm tra trạng thái lưu của bảng đơn hàng ba ô. Tạo bảng chưa khởi tạo với bộ đếm và ba ô trống. |
| [persistence/pen_produce_save_schema.gd](persistence/pen_produce_save_schema.gd) | — | `RefCounted` | 31 | Kiểm tra dữ liệu lưu kho sản phẩm chuồng trước khi khôi phục. Dữ liệu chỉ chứa mã vật phẩm và số lượng. Resource thực được tra từ catalog. |
| [persistence/quality_save_schema.gd](persistence/quality_save_schema.gd) | `QualitySaveSchema` | `RefCounted` | 95 | Kiểm tra và chuyển dữ liệu chất lượng vật phẩm trong các container lưu game. Mỗi ô chứa mã vật phẩm, tổng số lượng và mảng số lượng theo ba cấp chất lượng. |
| [persistence/save_catalog.gd](persistence/save_catalog.gd) | `SaveCatalog` | `RefCounted` | 71 | Danh mục resource có sẵn trong game dùng để kiểm tra và khôi phục save. Các mã trong JSON được đối chiếu với danh mục thay vì tải đường dẫn từ save. |
| [persistence/save_manager.gd](persistence/save_manager.gd) | `GameSaveManager` | `Node` | 284 | Dịch vụ điều phối chọn profile, tải, lưu tự động và lưu khi thoát. Repository thực hiện IO, WorldStateAdapter chụp và khôi phục scene. **Signals:** `status_changed`, `operation_finished`. |
| [persistence/save_repository.gd](persistence/save_repository.gd) | `SaveRepository` | `RefCounted` | 21 | Hợp đồng backend đọc và ghi snapshot của profile. Hàm triển khai có thể đồng bộ hoặc coroutine; nơi gọi dùng await. |
| [persistence/save_schema.gd](persistence/save_schema.gd) | `SaveSchema` | `RefCounted` | 669 | Biên dữ liệu lưu có phiên bản, dùng chung cho backend cục bộ và backend khác. Snapshot dùng dữ liệu cơ bản và mã resource được kiểm tra qua SaveCatalog. |
| [persistence/tree_save_schema.gd](persistence/tree_save_schema.gd) | `TreeSaveSchema` | `RefCounted` | 54 | Kiểm tra dữ liệu cây đã lưu trước khi thay đổi thế giới hoặc túi đồ. Kiểm tra loại và vị trí cây, các mốc thời gian, ghép cây ăn quả và trạng thái chặt, đào gốc cây gỗ. |
| [persistence/tutorial_save_schema.gd](persistence/tutorial_save_schema.gd) | `TutorialSaveSchema` | `RefCounted` | 28 | Tạo và kiểm tra dữ liệu trạng thái hướng dẫn người chơi. Tạo trạng thái mặc định: bật hướng dẫn, chưa bỏ qua và chưa xem mục nào. |
| [persistence/worker_save_schema.gd](persistence/worker_save_schema.gd) | `WorkerSaveSchema` | `RefCounted` | 160 | Tạo và kiểm tra dữ liệu lưu của hệ thống công nhân. Việc kiểm tra bao gồm cấu hình tự động trồng, nâng cấp, danh sách công nhân, kho vật phẩm, thời điểm mô phỏng và công việc đang… |
| [persistence/world_persistence.gd](persistence/world_persistence.gd) | `WorldPersistence` | `Node` | 100 | Gắn dịch vụ lưu vào scene thế giới đang chạy và hiển thị thông báo lưu/tải. |
| [persistence/world_state_adapter.gd](persistence/world_state_adapter.gd) | `WorldStateAdapter` | `RefCounted` | 498 | Chuyển đổi giữa scene FarmWorld đang chạy và snapshot dữ liệu lưu. |

### 4.24. Định nghĩa Resource, Quy tắc Domain & Script Editor (`scripts/`) — 31 file

Các lớp `Resource` cấu hình dữ liệu game (cây, vật nuôi, hoa, item, shop, công thức, nâng cấp...), helper thuần và tool headless.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [scripts/animal_shop_offer.gd](scripts/animal_shop_offer.gd) | `AnimalShopOffer` | `Resource` | 21 | Một lựa chọn mua vật nuôi và quy tắc tính giá bán lại. Định nghĩa vật nuôi được giao dịch. Giá mua bằng xu. Kiểm tra định nghĩa vật nuôi hợp lệ và giá trong khoảng 1–1.000.000 xu. |
| [scripts/animals/animal_definition.gd](scripts/animals/animal_definition.gd) | `AnimalDefinition` | `Resource` | 87 | Cấu hình dùng chung của một loại vật nuôi. Resource chứa các thông số di chuyển, hành vi, nhu cầu, hình ảnh, môi trường sống và vòng đời. |
| [scripts/animals/animal_production_definition.gd](scripts/animals/animal_production_definition.gd) | `AnimalProductionDefinition` | `Resource` | 19 | Cấu hình sản phẩm và chu kỳ tạo sản phẩm của vật nuôi. Tên class được giữ để các resource sản xuất hiện có tiếp tục tham chiếu. |
| [scripts/animals/animal_types.gd](scripts/animals/animal_types.gd) | `AnimalTypes` | `RefCounted` | 6 | Các loại vật nuôi được dùng chung trong dữ liệu và logic game. Mã loài theo thứ tự khai báo. |
| [scripts/cooking_recipe.gd](scripts/cooking_recipe.gd) | `CookingRecipe` | `Resource` | 46 | Công thức chế biến gồm nguyên liệu, chi phí, sản phẩm và thời gian nấu. Các mảng nguyên liệu, số lượng và chất lượng tương ứng theo chỉ số. |
| [scripts/crop_definition.gd](scripts/crop_definition.gd) | `CropDefinition` | `Resource` | 22 | Dữ liệu dùng chung cho một loại cây trồng và sản phẩm thu hoạch. Mã nhận diện loại cây trồng. Bốn ảnh của các giai đoạn sinh trưởng. Thời gian sinh trưởng tính bằng giây. |
| [scripts/farm_health_rules.gd](scripts/farm_health_rules.gd) | — | `Resource` | 20 | Các thông số cân bằng sức khỏe dùng chung cho cây trồng và vật nuôi. Trạng thái riêng của từng cây hoặc con vật được quản lý ở nơi khác. Xác suất phát sinh sâu bệnh ở cây trồng. |
| [scripts/farm_storage_definition.gd](scripts/farm_storage_definition.gd) | `FarmStorageDefinition` | `Resource` | 26 | Cấu hình kho và loại vật phẩm được phép cất trong kho. Kho nông sản và kho vật tư có quy tắc nhận vật phẩm riêng. |
| [scripts/fertile_soil.gd](scripts/fertile_soil.gd) | `FertileSoil` | `RefCounted` | 32 | Xác định ô đất màu mỡ từ tọa độ bằng bố cục xác định theo phiên bản. Bố cục phiên bản 1 đã cố định để kết quả nhất quán với dữ liệu đã lưu. |
| [scripts/flower_definition.gd](scripts/flower_definition.gd) | `FlowerDefinition` | `Resource` | 20 | Dữ liệu dùng chung của một loài hoa, gồm năm ảnh theo giai đoạn sinh trưởng. Mã ổn định của loài hoa. Tên hiển thị. Năm ảnh tương ứng năm giai đoạn phát triển. |
| [scripts/flower_garden_layout.gd](scripts/flower_garden_layout.gd) | — | `RefCounted` | 41 | Hình học bốn khối vườn hoa 5×4 và chuyển tọa độ lưu cũ. Bố cục giữ các mã ô lịch sử để tương thích dữ liệu đã lưu. Số cột của lưới logic gồm khoảng cách giữa các khối. |
| [scripts/grass/audit_farm_grass.gd](scripts/grass/audit_farm_grass.gd) | — | `SceneTree` | 77 | Read-only G4 mapping: exact raw pixel matches, no guessed grass tiles. |
| [scripts/honey_combo_catalog.gd](scripts/honey_combo_catalog.gd) | `HoneyComboCatalog` | `RefCounted` | 64 | Xác định loại mật từ hoa quanh tổ ong theo thứ tự ưu tiên công thức. Công thức lai được xét trước công thức một loài. |
| [scripts/item_definition.gd](scripts/item_definition.gd) | `ItemDefinition` | `Resource` | 46 | Định nghĩa dùng chung của một loại vật phẩm trong inventory. Các trường chuyên biệt cho công cụ, hạt giống, thức ăn và booster được diễn giải theo [member item_type] bởi hệ thống s… |
| [scripts/objective_catalog.gd](scripts/objective_catalog.gd) | `ObjectiveCatalog` | `Resource` | 25 | Danh sách mục tiêu theo thứ tự cùng quy tắc kiểm tra dữ liệu cấu hình. Các bước mục tiêu được cấu hình. |
| [scripts/objective_definition.gd](scripts/objective_definition.gd) | `ObjectiveDefinition` | `Resource` | 18 | Cấu hình mục tiêu có mã ổn định và chuỗi nguồn để bản địa hóa. Mã nhận diện mục tiêu. Chuỗi nguồn của tiêu đề. Chuỗi nguồn mô tả mục tiêu. |
| [scripts/order_catalog.gd](scripts/order_catalog.gd) | `OrderCatalog` | `Resource` | 25 | Danh mục đơn hiện hành và liên kết đến danh mục đơn cũ. Các đơn hiện có trong danh mục. Danh mục cũ giúp hoàn thành đơn đã phát hành theo số lượng và thưởng gốc. |
| [scripts/order_definition.gd](scripts/order_definition.gd) | `OrderDefinition` | `Resource` | 30 | Cấu hình một đơn đặt nông sản với mã ổn định dùng trong dữ liệu lưu. Các mảng [member items] và [member amounts] tương ứng theo chỉ số. |
| [scripts/pen_upgrade_catalog.gd](scripts/pen_upgrade_catalog.gd) | `PenUpgradeCatalog` | `Resource` | 33 | Bảng giá nâng cấp riêng cho ba loại chuồng, tra cứu bằng mã chuồng ổn định. Ánh xạ mã chuồng sang loại coop, barn hoặc pond. |
| [scripts/pot_definition.gd](scripts/pot_definition.gd) | `PotDefinition` | `Resource` | 28 | Cấu hình hình ảnh của chậu hoa dùng trong editor và khi chạy game. FlowerPot quản lý trạng thái gameplay của chậu. |
| [scripts/produce_price.gd](scripts/produce_price.gd) | `ProducePrice` | `Resource` | 12 | Giá bán của một loại nông sản, cấu hình bằng resource trong editor. Định nghĩa vật phẩm phải thuộc loại nông sản và có mã không rỗng. Giá bán cho một đơn vị, tính bằng xu. |
| [scripts/produce_price_catalog.gd](scripts/produce_price_catalog.gd) | `ProducePriceCatalog` | `Resource` | 22 | Danh mục giá bán nông sản, tra cứu theo mã vật phẩm. Các mức giá được cấu hình cho danh mục. Yêu cầu danh mục có ít nhất một mục hợp lệ và không lặp mã vật phẩm. |
| [scripts/rebuild_decorative_tree_shadows.gd](scripts/rebuild_decorative_tree_shadows.gd) | — | `SceneTree` | 125 | Rebuild the static shadow scene after painting/moving decorative trees. godot --headless --path . --script res://scripts/rebuild_decorative_tree_shadows.gd |
| [scripts/shop_catalog.gd](scripts/shop_catalog.gd) | `ShopCatalog` | `Resource` | 12 | Dữ liệu hiển thị cửa hàng và các danh sách hàng bán. Tên cửa hàng hiển thị cho người chơi. Các mã danh mục được hiển thị. Các lựa chọn mua vật phẩm. Các lựa chọn mua vật nuôi. |
| [scripts/shop_offer.gd](scripts/shop_offer.gd) | `ShopOffer` | `Resource` | 12 | Một mặt hàng được hiển thị trong danh mục cửa hàng. Nhóm hiển thị và loại giao dịch của mặt hàng. |
| [scripts/tool_upgrade_catalog.gd](scripts/tool_upgrade_catalog.gd) | `ToolUpgradeCatalog` | `Resource` | 30 | Danh mục giá và điều kiện nâng cấp cho từng công cụ và cấp đích. Các lựa chọn mua nâng cấp. |
| [scripts/tool_upgrade_offer.gd](scripts/tool_upgrade_offer.gd) | `ToolUpgradeOffer` | `Resource` | 15 | Cấu hình một cấp nâng cấp công cụ và điều kiện mua tương ứng. Mã công cụ được nâng cấp. Cấp nhận được sau khi mua. Chi phí bằng xu. Số cột đất đã mua cần đạt trước khi nâng cấp. |
| [scripts/tree_definition.gd](scripts/tree_definition.gd) | `TreeDefinition` | `Resource` | 55 | Dữ liệu dùng chung của một loại cây; trạng thái từng cây được lưu riêng. Nhóm cây ăn quả hoặc cây lấy gỗ. |
| [scripts/tree_plot_upgrade_catalog.gd](scripts/tree_plot_upgrade_catalog.gd) | `TreePlotUpgradeCatalog` | `Resource` | 26 | Bảng giá nâng cấp ô trồng cây ăn quả và cây lấy gỗ. Ánh xạ mã loại cây sang mảng 16 mức giá tăng dần. Kiểm tra đủ hai nhóm, mỗi nhóm có 16 giá nguyên hữu hạn tăng nghiêm ngặt. |
| [scripts/workers/worker_definition.gd](scripts/workers/worker_definition.gd) | `WorkerDefinition` | `Resource` | 22 | Cấu hình hình ảnh và tốc độ cho một loại công nhân. Chiến lược [WorkerRole] xử lý tìm việc, hành động và đóng góp khi offline. Mã công nhân dùng để nhận diện cấu hình. |
| [scripts/workers/worker_upgrade_catalog.gd](scripts/workers/worker_upgrade_catalog.gd) | `WorkerUpgradeCatalog` | `Resource` | 27 | Bảng giá bằng xu cho các hướng nâng cấp công nhân. Giá các cấp tăng tốc. Giá nâng cấp cuốc. Giá nâng cấp gieo hạt. Giá nâng cấp tưới nước. Giá nâng cấp thu hoạch. |

### 4.25. Biến thể hiển thị công trình (`scenes/buildings/`) — 16 file

Script gắn trực tiếp trên các node công trình để chọn biến thể sprite trong editor và runtime.

| File | `class_name` | `extends` | Dòng | Mô tả & Signal chính |
|---|---|---|---:|---|
| [scenes/buildings/houses/house_1.gd](scenes/buildings/houses/house_1.gd) | — | `StaticBody2D` | 74 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/houses/house_2.gd](scenes/buildings/houses/house_2.gd) | — | `StaticBody2D` | 70 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/houses/house_3.gd](scenes/buildings/houses/house_3.gd) | — | `StaticBody2D` | 70 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/houses/house_4.gd](scenes/buildings/houses/house_4.gd) | — | `StaticBody2D` | 58 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/houses/house_5.gd](scenes/buildings/houses/house_5.gd) | — | `StaticBody2D` | 70 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/unique_buildings/barn.gd](scenes/buildings/unique_buildings/barn.gd) | — | `StaticBody2D` | 57 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/unique_buildings/blacksmith_house.gd](scenes/buildings/unique_buildings/blacksmith_house.gd) | — | `StaticBody2D` | 35 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/unique_buildings/church.gd](scenes/buildings/unique_buildings/church.gd) | — | `StaticBody2D` | 53 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/unique_buildings/coop.gd](scenes/buildings/unique_buildings/coop.gd) | `CoopAppearance` | `StaticBody2D` | 99 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. Sprite nhận hình ảnh của công trình. |
| [scenes/buildings/unique_buildings/fisherman_house.gd](scenes/buildings/unique_buildings/fisherman_house.gd) | — | `StaticBody2D` | 47 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/unique_buildings/greenhouse.gd](scenes/buildings/unique_buildings/greenhouse.gd) | — | `StaticBody2D` | 53 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/unique_buildings/inn.gd](scenes/buildings/unique_buildings/inn.gd) | — | `StaticBody2D` | 35 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/unique_buildings/market_stalls.gd](scenes/buildings/unique_buildings/market_stalls.gd) | — | `StaticBody2D` | 37 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/unique_buildings/shed.gd](scenes/buildings/unique_buildings/shed.gd) | — | `StaticBody2D` | 47 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/unique_buildings/silo.gd](scenes/buildings/unique_buildings/silo.gd) | — | `StaticBody2D` | 31 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |
| [scenes/buildings/unique_buildings/windmill.gd](scenes/buildings/unique_buildings/windmill.gd) | — | `StaticBody2D` | 31 | Chọn và cập nhật hình ảnh biến thể công trình trong editor và khi chạy game. Setter của variant cập nhật sprite nếu node hình ảnh đã sẵn sàng. |

## 5. Chỉ mục Scene chính

### World (`world/`)
- [`world/butterfly_swarm.tscn`](world/butterfly_swarm.tscn)
- [`world/farm_landscape.tscn`](world/farm_landscape.tscn)
- [`world/loading_screen.tscn`](world/loading_screen.tscn)
- [`world/main_world.tscn`](world/main_world.tscn)
- [`world/start_menu.tscn`](world/start_menu.tscn)

### Gameplay, Nhân vật, Công trình & UI (`scenes/`)

| Nhóm thư mục | Số scene `.tscn` | Danh sách scene |
|---|---:|---|
| `scenes/animals/` | 16 | [`animal.tscn`](scenes/animals/animal.tscn), [`animal_card.tscn`](scenes/animals/animal_card.tscn), [`animal_pen.tscn`](scenes/animals/animal_pen.tscn), [`chicken.tscn`](scenes/animals/chicken.tscn), [`cow.tscn`](scenes/animals/cow.tscn), [`duck.tscn`](scenes/animals/duck.tscn), [`feed_trough.tscn`](scenes/animals/feed_trough.tscn), [`goose.tscn`](scenes/animals/goose.tscn), [`livestock_feed_trough.tscn`](scenes/animals/livestock_feed_trough.tscn), [`pen_board.tscn`](scenes/animals/pen_board.tscn), [`pen_dashboard.tscn`](scenes/animals/pen_dashboard.tscn), [`pen_produce_access.tscn`](scenes/animals/pen_produce_access.tscn), [`pond_pen.tscn`](scenes/animals/pond_pen.tscn), [`rooster.tscn`](scenes/animals/rooster.tscn), [`sheep.tscn`](scenes/animals/sheep.tscn), [`water_trough.tscn`](scenes/animals/water_trough.tscn) |
| `scenes/buildings/` | 32 | [`cattle_barn.tscn`](scenes/buildings/converted_farm/cattle_barn.tscn), [`chicken_coop.tscn`](scenes/buildings/converted_farm/chicken_coop.tscn), [`produce_warehouse.tscn`](scenes/buildings/converted_farm/produce_warehouse.tscn), [`seed_storage.tscn`](scenes/buildings/converted_farm/seed_storage.tscn), [`house_1.tscn`](scenes/buildings/houses/house_1.tscn), [`house_2.tscn`](scenes/buildings/houses/house_2.tscn), [`house_3.tscn`](scenes/buildings/houses/house_3.tscn), [`house_4.tscn`](scenes/buildings/houses/house_4.tscn), [`house_5.tscn`](scenes/buildings/houses/house_5.tscn), [`crop_seed_store.tscn`](scenes/buildings/online_farm/crop_seed_store.tscn), [`flower_seed_store.tscn`](scenes/buildings/online_farm/flower_seed_store.tscn), [`livestock_shop.tscn`](scenes/buildings/online_farm/livestock_shop.tscn), [`produce_warehouse.tscn`](scenes/buildings/online_farm/produce_warehouse.tscn), [`restaurant.tscn`](scenes/buildings/online_farm/restaurant.tscn), [`seed_storage.tscn`](scenes/buildings/online_farm/seed_storage.tscn), [`tool_upgrade_store.tscn`](scenes/buildings/online_farm/tool_upgrade_store.tscn), [`flower_shop.tscn`](scenes/buildings/shops/flower_shop.tscn), [`pet_shop.tscn`](scenes/buildings/shops/pet_shop.tscn), [`seed_flower_shop.tscn`](scenes/buildings/shops/seed_flower_shop.tscn), [`barn.tscn`](scenes/buildings/unique_buildings/barn.tscn), [`blacksmith_house.tscn`](scenes/buildings/unique_buildings/blacksmith_house.tscn), [`church.tscn`](scenes/buildings/unique_buildings/church.tscn), [`coop.tscn`](scenes/buildings/unique_buildings/coop.tscn), [`fisherman_house.tscn`](scenes/buildings/unique_buildings/fisherman_house.tscn), [`greenhouse.tscn`](scenes/buildings/unique_buildings/greenhouse.tscn), [`inn.tscn`](scenes/buildings/unique_buildings/inn.tscn), [`market_stalls.tscn`](scenes/buildings/unique_buildings/market_stalls.tscn), [`produce_warehouse.tscn`](scenes/buildings/unique_buildings/produce_warehouse.tscn), [`seed_storage.tscn`](scenes/buildings/unique_buildings/seed_storage.tscn), [`shed.tscn`](scenes/buildings/unique_buildings/shed.tscn), [`silo.tscn`](scenes/buildings/unique_buildings/silo.tscn), [`windmill.tscn`](scenes/buildings/unique_buildings/windmill.tscn) |
| `scenes/characters/` | 7 | [`blacksmith_merchant.tscn`](scenes/characters/blacksmith_merchant.tscn), [`flower_merchant.tscn`](scenes/characters/flower_merchant.tscn), [`pet_merchant.tscn`](scenes/characters/pet_merchant.tscn), [`player.tscn`](scenes/characters/player.tscn), [`produce_buyer.tscn`](scenes/characters/produce_buyer.tscn), [`seed_flower_merchant.tscn`](scenes/characters/seed_flower_merchant.tscn), [`shop_merchant.tscn`](scenes/characters/shop_merchant.tscn) |
| `scenes/crops/` | 1 | [`crop.tscn`](scenes/crops/crop.tscn) |
| `scenes/flowers/` | 3 | [`flower_garden.tscn`](scenes/flowers/flower_garden.tscn), [`flower_garden_border.tscn`](scenes/flowers/flower_garden_border.tscn), [`flower_pot.tscn`](scenes/flowers/flower_pot.tscn) |
| `scenes/storage/` | 2 | [`storage_access.tscn`](scenes/storage/storage_access.tscn), [`storage_menu.tscn`](scenes/storage/storage_menu.tscn) |
| `scenes/trees/` | 13 | [`big_birch_tree.tscn`](scenes/trees/big_birch_tree.tscn), [`big_fruit_tree.tscn`](scenes/trees/big_fruit_tree.tscn), [`big_oak_tree.tscn`](scenes/trees/big_oak_tree.tscn), [`big_spruce_tree.tscn`](scenes/trees/big_spruce_tree.tscn), [`medium_birch_tree.tscn`](scenes/trees/medium_birch_tree.tscn), [`medium_fruit_tree.tscn`](scenes/trees/medium_fruit_tree.tscn), [`medium_oak_tree.tscn`](scenes/trees/medium_oak_tree.tscn), [`medium_spruce_tree.tscn`](scenes/trees/medium_spruce_tree.tscn), [`small_birch_tree.tscn`](scenes/trees/small_birch_tree.tscn), [`small_fruit_tree.tscn`](scenes/trees/small_fruit_tree.tscn), [`small_oak_tree.tscn`](scenes/trees/small_oak_tree.tscn), [`small_spruce_tree.tscn`](scenes/trees/small_spruce_tree.tscn), [`tree_plot_menu.tscn`](scenes/trees/tree_plot_menu.tscn) |
| `scenes/ui/` | 12 | [`animal_info.tscn`](scenes/ui/animal_info.tscn), [`cooking.tscn`](scenes/ui/cooking.tscn), [`grafting.tscn`](scenes/ui/grafting.tscn), [`hotbar.tscn`](scenes/ui/hotbar.tscn), [`inventory.tscn`](scenes/ui/inventory.tscn), [`merchant_interaction.tscn`](scenes/ui/merchant_interaction.tscn), [`orders.tscn`](scenes/ui/orders.tscn), [`cozy_hud_preview.tscn`](scenes/ui/previews/cozy_hud_preview.tscn), [`produce_sale_row.tscn`](scenes/ui/produce_sale_row.tscn), [`produce_sales.tscn`](scenes/ui/produce_sales.tscn), [`shop.tscn`](scenes/ui/shop.tscn), [`workers.tscn`](scenes/ui/workers.tscn) |
| `scenes/workers/` | 2 | [`crop_worker.tscn`](scenes/workers/crop_worker.tscn), [`worker_board.tscn`](scenes/workers/worker_board.tscn) |
| `scenes/objects/` | 1,757 | Thư viện prop & đồ trang trí thế giới — xem chỉ mục riêng tại [`docs/object_scenes_index.json`](docs/object_scenes_index.json) và [`docs/object_scenes.md`](docs/object_scenes.md) |

## 6. Tài nguyên dữ liệu, Shader, Tileset & Bản địa hóa

### Tài nguyên cấu hình gameplay (`.tres`)
- **Vật nuôi (`animals/`):** 64 định nghĩa loài/biến thể (`animals/definitions/`) + 64 cấu hình sản xuất (`animals/productions/`), thuộc các nhóm: chicken, rooster, cow, duck, goose, horse, pig, sheep.
- **Cây trồng (`crops/`):** 22 cây ruộng trong `crops/field/`: `beetroot, bell_pepper, broccoli, cabbage, carrot, chili_pepper, corn, cucumber, eggplant, garlic, green_bell_pepper, leek, onion, parsnip, potato, pumpkin, radish, strawberry, sunflower, tomato, wheat, yellow_bell_pepper`; kèm `berries/` (10), `fruit_objects/` (5), `fruit_trees/` (7), `grapes_bower/` (5).
- **Hoa (`flowers/`):** 30 loài hoa (`flowers/definitions/`), 90 frame sprites (`flowers/frames/`), cấu hình chậu `empty_pot_frames.tres`, `garden_floor.tres`, `pot_collision.tres`.
- **Vật phẩm (`items/` — 187 `.tres`):**
  - `seeds/` (52), `trees/` (31), `flowers/` (30), `cooked/` (23), `harvest_produces/` (22), `honey/` (9), `animal_produces/` (7)
  - **Công cụ (`items/tools/`):** [`axe`](items/tools/axe.tres), [`hoe`](items/tools/hoe.tres), [`watering_can`](items/tools/watering_can.tres)
  - **Tăng cường & thuốc (`items/boosters/`):** [`animal_medicine`](items/boosters/animal_medicine.tres), [`animal_tonic`](items/boosters/animal_tonic.tres), [`crop_fertilizer`](items/boosters/crop_fertilizer.tres), [`grafting_wax`](items/boosters/grafting_wax.tres), [`herbicide`](items/boosters/herbicide.tres), [`pesticide`](items/boosters/pesticide.tres), [`root_tonic`](items/boosters/root_tonic.tres)
  - **Thức ăn vật nuôi (`items/feeds/`):** [`livestock_feed`](items/feeds/livestock_feed.tres), [`poultry_feed`](items/feeds/poultry_feed.tres)
  - **Đặt thế giới (`items/placeables/`):** [`beehive`](items/placeables/beehive.tres)
- **Cây lâu năm (`trees/`):** 21 định nghĩa trong `trees/definitions/`: `apple, autumn_maple, birch, blue_conifer, brown_palm, cherry, evergreen_spruce, flowering_cactus, golden_aspen, golden_birch, magic_blue, oak, orange_oak, palm, peach, pear, pink_blossom, purple_blossom, red_maple, spruce, willow`.
- **Hệ thống tổng hợp (`resources/`):**
  - Cửa hàng (`resources/shops/`): [`blacksmith.tres`](resources/shops/blacksmith.tres), [`farm_supply.tres`](resources/shops/farm_supply.tres), [`flower_shop.tres`](resources/shops/flower_shop.tres), [`pet_shop.tres`](resources/shops/pet_shop.tres), [`produce_prices.tres`](resources/shops/produce_prices.tres), [`seed_flower_shop.tres`](resources/shops/seed_flower_shop.tres) + 64 offer vật nuôi (`resources/shops/animals/`).
  - Nấu ăn (`resources/kitchen/recipes/`): 25 công thức (`CookingRecipe`).
  - Kho (`resources/storage/`): [`farm_supply_storage.tres`](resources/storage/farm_supply_storage.tres), [`produce_warehouse.tres`](resources/storage/produce_warehouse.tres).
  - Nâng cấp & Hệ thống: [`resources/tools/upgrades.tres`](resources/tools/upgrades.tres), [`resources/animals/pen_upgrades.tres`](resources/animals/pen_upgrades.tres), [`resources/trees/plot_upgrades.tres`](resources/trees/plot_upgrades.tres), [`resources/workers/crop_hand.tres`](resources/workers/crop_hand.tres), [`resources/workers/upgrades.tres`](resources/workers/upgrades.tres), [`resources/bees/beehive.tres`](resources/bees/beehive.tres), [`resources/farm_health_rules.tres`](resources/farm_health_rules.tres), [`resources/objectives/onboarding.tres`](resources/objectives/onboarding.tres), [`resources/orders/farm_orders.tres`](resources/orders/farm_orders.tres), [`resources/orders/legacy_orders_v15.tres`](resources/orders/legacy_orders_v15.tres).
  - Giao diện & Theme: `resources/ui/` (11 `.tres` gồm `game_theme.tres`, `game_font.tres`) và `resources/ui/cozy_hud/` (9 `.tres`).
- **Thời tiết (`weather/`):** `clouds/cloud_01..04.tres`, `rain_drop.tres`.

### Shader (`shaders/` — 10 `.gdshader` + 2 `.gdshaderinc`)

| Shader | Mô tả |
|---|---|
| [`shaders/bubble_flip_horizontal.gdshader`](shaders/bubble_flip_horizontal.gdshader) | Lật ngang sprite bong bóng thoại mà vẫn giữ tint (nhãn con dùng material riêng). |
| [`shaders/decor_foliage.gdshader`](shaders/decor_foliage.gdshader) | Gió và tương tác uốn cong cho cây cỏ/trang trí tĩnh theo atlas. |
| [`shaders/grass_actor_bend.gdshaderinc`](shaders/grass_actor_bend.gdshaderinc) | Include chia sẻ mảng `actor_segments[96]` để cỏ GPU rẽ theo nhân vật/vật nuôi. |
| [`shaders/grass_farm.gdshader`](shaders/grass_farm.gdshader) | Shader cỏ GPU có chiếu sáng (`CanvasModulate` + `PointLight2D`) dùng trên farm chính. |
| [`shaders/grass_field.gdshader`](shaders/grass_field.gdshader) | Shader cỏ GPU unshaded tham chiếu cho kiểm thử G1–G3. |
| [`shaders/grass_field_core.gdshaderinc`](shaders/grass_field_core.gdshaderinc) | Logic lõi gió, animation frame và hình học cho cỏ GPU. |
| [`shaders/grass_tilemap.gdshader`](shaders/grass_tilemap.gdshader) | Shader gắn lên tile cỏ giữ lại trong `TileMapLayer` để bảo toàn thứ tự vẽ. |
| [`shaders/interaction_outline.gdshader`](shaders/interaction_outline.gdshader) | Viền sáng highlight mục tiêu tương tác. |
| [`shaders/kapybara_water_key.gdshader`](shaders/kapybara_water_key.gdshader) | Chroma-key nền nước dựa theo texel góc trên bên trái. |
| [`shaders/plant_focus.gdshader`](shaders/plant_focus.gdshader) | Biến dạng gió khớp `AtlasTexture` và lớp phủ sáng cho cây được nhắm. |
| [`shaders/plant_wind.gdshader`](shaders/plant_wind.gdshader) | Biến dạng đung đưa theo gió, ghim mép dưới của cây trồng vào mặt đất. |
| [`shaders/player_occlusion.gdshader`](shaders/player_occlusion.gdshader) | Vẽ silhouette người chơi khi bị sprite/tile tiền cảnh che khuất. |

### Tileset, SpriteFrames, Bản địa hóa & Assets
- **Tilesets (`tilesets/`):** 39 file `.tres` (địa hình raised grass, đường gạch, hàng rào, ao, công trình nhà/cửa hàng/đặc biệt, nội ngoại thất, merged tilesets).
- **SpriteFrames (`sprite_frames/`):** 133 file `.tres` (`animals/` 97, `outdoor_decor/` 14, `house_decor/` 11, `character/` 8, `weather/` 2, `grass_scatters/` 1).
- **Bản địa hóa (`localization/`):** [`localization/en.po`](localization/en.po) (tiếng Anh) và [`localization/vi.po`](localization/vi.po) (tiếng Việt).
- **Assets (`assets/` & `icons/`):** ~1.494 file hình/âm thanh/font trong `assets/` (gồm 114 file âm thanh trong `assets/sound/`) và 278 icon trong `icons/`.

## 7. Kiểm thử, Build Web & Script tự động hóa

### Suite kiểm thử GUT ([`.gutconfig.json`](.gutconfig.json))
- Cấu hình: thư mục `res://tests/unit` và `res://tests/integration` (`include_subdirs: true`, `prefix: test_`, `suffix: .gd`).
- **Unit tests (`tests/unit/` — 51 file):** `test_animal_growth, test_animal_needs, test_animal_pen, test_animal_production, test_animal_trade_service, test_animal_trough, test_beehive_production, test_boosters, test_butterfly_roaming, test_character_components, test_chef_cooking, test_crop_growth, test_decor_foliage, test_farm_health, test_farm_storage, test_farming_query_cost, test_farming_rules, test_fence_terrain, test_flower_pot_visual, test_flower_pots, test_game_profiles, test_grass_chunks, test_grass_farm, test_grass_gpu, test_grass_interactions, test_improvements, test_inventory, test_item_quality, test_land_expansion, test_objectives, test_orders, test_p0_sound, test_pen_offline, test_pen_produce_storage, test_plant_motion, test_pollination_assignment, test_produce_sale_service, test_save_repository, test_shop_service, test_status_bubbles, test_tool_selection, test_tool_upgrades, test_touch_gestures, test_trees, test_trough_refilling, test_tutorial, test_visual_motion_component, test_weather_schedule, test_worker_compile, test_worker_performance, test_worker_roles`
- **Integration tests (`tests/integration/` — 97 file):** kiểm thử toàn bộ vòng lặp gameplay (farming, animals, barn/pond/waterfowl, beehives/honey, flowers, trees/grafting, cooking, shops/orders/sales/economy, storage, workers, weather, persistence v43, mobile/UI, audio, GPU grass).
- **Performance tests (`tests/performance/` — 5 file):** `investigate_workers, profile_dev, profile_workers, worker_care_benchmark, worker_upgrades_benchmark`
- **Support & Fixtures (`tests/support/` — 82 file) + Root (`tests/`):** `farmer_bob_test.gd`

### Script Python, Node.js & Build Web (`scripts/`, [`export_presets.cfg`](export_presets.cfg))
- **Export preset:** `Web` (`platform="Web"`) trong [`export_presets.cfg`](export_presets.cfg).
- **Danh sách script tự động hóa:**
  - [`scripts/benchmark_offline_load.py`](scripts/benchmark_offline_load.py)
  - [`scripts/benchmark_startup_load.py`](scripts/benchmark_startup_load.py)
  - [`scripts/build_web.py`](scripts/build_web.py)
  - [`scripts/compare_offline_states.py`](scripts/compare_offline_states.py)
  - [`scripts/grass/run_grass_g1.py`](scripts/grass/run_grass_g1.py)
  - [`scripts/maintenance/audit_resources.py`](scripts/maintenance/audit_resources.py)
  - [`scripts/pixellab.mjs`](scripts/pixellab.mjs)
  - [`scripts/prepare_worker_baseline.py`](scripts/prepare_worker_baseline.py)
  - [`scripts/run_chef_qa.py`](scripts/run_chef_qa.py)
  - [`scripts/run_coop_review.py`](scripts/run_coop_review.py)
  - [`scripts/run_crop_worker_qa.py`](scripts/run_crop_worker_qa.py)
  - [`scripts/run_economy_balance_qa.py`](scripts/run_economy_balance_qa.py)
  - [`scripts/run_forestry_qa.py`](scripts/run_forestry_qa.py)
  - [`scripts/run_grafting_qa.py`](scripts/run_grafting_qa.py)
  - [`scripts/run_honey_qa.py`](scripts/run_honey_qa.py)
  - [`scripts/run_hotbar_skin_qa.py`](scripts/run_hotbar_skin_qa.py)
  - [`scripts/run_locked_grass_qa.py`](scripts/run_locked_grass_qa.py)
  - [`scripts/run_planting_s5_qa.py`](scripts/run_planting_s5_qa.py)
  - [`scripts/run_quality_qa.py`](scripts/run_quality_qa.py)
  - [`scripts/run_storage_qa.py`](scripts/run_storage_qa.py)
  - [`scripts/run_supply_flow_qa.py`](scripts/run_supply_flow_qa.py)
  - [`scripts/run_tool_upgrade_qa.py`](scripts/run_tool_upgrade_qa.py)
  - [`scripts/run_worker_upgrades_qa.py`](scripts/run_worker_upgrades_qa.py)
  - [`scripts/run_workers_qa.py`](scripts/run_workers_qa.py)
  - [`scripts/serve_web.py`](scripts/serve_web.py)

## 8. Bản đồ tài liệu & Chỉ mục phụ trợ

### Tài liệu tham chiếu cốt lõi (`docs/`)
- **Kiến trúc & Runtime:** [`docs/runtime_system_reference.md`](docs/runtime_system_reference.md) (tham chiếu runtime hiện tại), [`docs/system_design.md`](docs/system_design.md) (ảnh chụp lịch sử commit `83ee633`), [`docs/architecture_refactor_plan.md`](docs/architecture_refactor_plan.md), [`docs/architecture_refactor_results.md`](docs/architecture_refactor_results.md).
- **Dữ liệu & Công cụ:** [`docs/saving.md`](docs/saving.md), [`docs/object_scenes.md`](docs/object_scenes.md), [`docs/object_scenes_index.json`](docs/object_scenes_index.json), [`docs/localization.md`](docs/localization.md), [`docs/web_build.md`](docs/web_build.md), [`docs/pixellab_setup.md`](docs/pixellab_setup.md), [`docs/pixellab_world_style.md`](docs/pixellab_world_style.md).
- **Phân hệ gameplay (`docs/*.md` — tổng 121 file `.md` cấp cao):**
  - *Nông nghiệp & Cây cối:* `farming.md`, `farming_design.md`, `crop_growth.md`, `crop_resources.md`, `farm_health.md`, `boosters.md`, `perennial_trees.md`, `staggered_trees.md`, `flowers.md`, `beehives.md`, `honey_batches.md`.
  - *Vật nuôi & Chuồng trại:* `animals.md`, `animal_feeding.md`, `animal_lifecycle.md`, `animal_refilling.md`, `animal_status_ui.md`, `barn_animals.md`, `waterfowl.md`, `pen_management.md`, `pen_offline.md`.
  - *Kinh tế, Kho, Bếp & Mở rộng:* `shops.md`, `produce_sales.md`, `orders_1c.md`, `economy_4a.md`, `economy_balance_b1.md`, `kitchen.md`, `farm_storage_s1.md`..`s3_s5.md`, `tool_upgrades.md`, `land_expansion.md`, `objectives_1a.md`, `objectives_1b.md`, `onboarding_2.md`, `starter_content.md`.
  - *Công nhân, Thời tiết, Cỏ GPU & UI/Mobile:* `workers_v1.md`, `hired_workers.md`, `crop_worker_automation.md`, `worker_upgrades_2026-11-08.md`, `weather.md`, `grass_gpu_design.md`, `grass_gpu_world.md`, `mobile_controls.md`, `mobile_ui.md`, `unified_interaction.md`, `ui_text.md`, `start_menu_and_profiles.md`.
  - *Tối ưu hiệu năng & Báo cáo:* [`START_HERE.md`](START_HERE.md), [`WORKER_OPTIMIZATION_SUMMARY.md`](WORKER_OPTIMIZATION_SUMMARY.md), `docs/performance_optimization_plan.md`, `docs/worker_optimization_2026-11-01.md`.

### Chỉ mục & Knowledge Base phụ trợ trong repo
- **XML / HTML API Docs:** [`xml_documents/`](xml_documents) (264 file XML Godot) & [`api-docs.html`](api-docs.html) — cập nhật ở commit `4e119f0f` (cách `HEAD` 4 commit); [`docs.html`](docs.html) (Đặc tả trò chơi).
- **Graphify Knowledge Graph:** [`graphify-out/GRAPH_REPORT.md`](graphify-out/GRAPH_REPORT.md), [`graphify-out/graph.json`](graphify-out/graph.json), [`graphify-out/graph.html`](graphify-out/graph.html) — dựng tại commit `4c16504d` (cũ hơn `HEAD` 34 commit; hiện Graphify chỉ index `.md`/`.py`/`.json`/ảnh, chưa parse `.gd`/`.tscn`).
- **AI Memory config:** [`.ai-memory.toml`](.ai-memory.toml) (`workspace = "default"`, `project = "duxhydrangtea-fantasy-farm"`; server cục bộ cổng `49374` hiện chưa chạy).
