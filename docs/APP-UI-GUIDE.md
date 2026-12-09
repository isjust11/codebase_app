# Codebase App — Hướng dẫn giao diện người dùng

Tài liệu mô tả **IA + UI** của app Flutter `codebase_app`: ứng dụng người dùng đa module (nội dung sức khỏe / tri thức + **Tạo thiệp EventLab**).

Phần thiệp bám hợp đồng template EventLab ([`templates/TEMPLATE-GUIDE.md`](../../templates/TEMPLATE-GUIDE.md), [`TEMPLATE-CONTRACT.md`](../../templates/TEMPLATE-CONTRACT.md)): Host chọn component theo `templateId`, dữ liệu slot theo `slots.schema.json`, theme tokens `--el-*`. Trên mobile, app đóng vai **client** (chọn mẫu → điền slot → preview → xuất bản / chia sẻ), không host Next.js.

---

## 1. Định vị sản phẩm

| Thành phần | Vai trò |
|------------|---------|
| **App shell** | Auth, home, tin tức, thư viện, settings, bottom nav |
| **Module nội dung** | Bài thuốc / dược cổ truyền, mẹo vặt, tri thức, khám phá, tìm kiếm |
| **Module Thiệp (EventLab)** | Catalog mẫu → editor slot → preview live → link mời / QR / khách mời |

App dùng **một design system** (`AppColorTokens`, `Base*` widgets). Mỗi module chỉ thêm pattern riêng, không tạo theme song song.

---

## 2. Hệ thống thiết kế (Design system)

### 2.1 Brand & màu

- `AppColorTokens` (ThemeExtension): `primary`, `primaryGradient`, `secondary`, `surface`, `border`, `title`, `hint`, `error`, `onPrimary`.
- Brand runtime: `purple` | `blue` | `terracotta` (Settings → ThemeCubit).
- Light / dark theo `ThemeCubit.mode`.

### 2.2 Typography & motion

- Label: `BaseTextLabel` (Inter / platform).
- Enter / shake / haptic: `BaseMotion` / `BaseEnter` trên input, button, snackbar, sheet, checkbox.
- Page transition (go_router): **slide + fade** (auth, detail); **fade** (list, settings, home).

### 2.3 Base widgets (bắt buộc tái sử dụng)

| Widget | Biến thể / ghi chú |
|--------|-------------------|
| `BaseScreen` | App bar (`BaseAppBar`), overlay loading, unfocus tap |
| `BaseBottomNavigationBar` | Pill indicator, blur, haptic |
| `BaseButton` | `primary` / `secondary` / `outline` / `text` / `danger` |
| `BaseTextInput` | Float label, validate + shake, loading |
| `BaseCheckbox` | Material / Cupertino + label |
| `BaseDropdown` | Sheet / picker |
| `BaseSnackBar` | success / error / info + motion |
| `CustomDialog` / bottom sheet | Token surface, stagger enter |
| `LoadingTemplate` | Overlay / inline, `LoadingType.system` |

### 2.4 Navigation

- Router: **go_router** + `AppRoutes` (`lib/app/router/app_router.dart`).
- Deep link thiệp (đề xuất): `/invite/:slug` mở WebView / in-app preview; `/events/:id/edit` mở editor.

---

## 3. Cấu trúc điều hướng chính

### 3.1 Bottom tabs (MainShell)

| Tab | Màn | Mục đích |
|-----|-----|----------|
| 0 Home | `HomeScreen` | Lối tắt module + tin nổi bật + bài thuốc |
| 1 Tin tức | `NewsListScreen` | Feed tin |
| 2 Bài thuốc | `FolkMedicineMenuScreen` | Dược cổ truyền / menu bài thuốc |
| 3 Thư viện | `LibraryScreen` | Dược liệu / herbal |
| 4 Cài đặt | `SettingScreen` | Tài khoản, theme, hỗ trợ |

### 3.2 Lối tắt từ Home (discovery strip)

- **Mẹo vặt** → `AppRoutes.tipList`
- **Bạn biết gì** (tri thức) → `AppRoutes.knowledgeList`
- **Khám phá** → `AppRoutes.discovery`
- **(Mới) Thiệp** → `AppRoutes.inviteHome` (catalog mẫu)

### 3.3 Sơ đồ module

```text
Splash → Login / Home
                ├─ News list → News detail
                ├─ Folk medicine menu → list → detail
                ├─ Herbal library → detail / author
                ├─ Tips → tip detail
                ├─ Knowledge → article
                ├─ Discovery → quick actions / search
                ├─ Profile / update profile
                └─ Thiệp (EventLab)
                     ├─ Catalog mẫu
                     ├─ Preview mẫu (schema + sample)
                     ├─ Editor sự kiện (slots)
                     ├─ Live preview (phone frame)
                     ├─ Publish → link / QR
                     └─ Khách mời & RSVP (tuỳ phase)
```

---

## 4. Auth & tài khoản

### 4.1 Login (`SignInScreen`)

- Hero title brand; 2 `BaseTextInput` (user / password).
- `BaseCheckbox` Remember me; link Quên mật khẩu.
- `BaseButton` primary Đăng nhập (+ biometric outline nếu bật).
- Social: Google `outline`, Facebook filled brand; link Đăng ký `text`.
- Lỗi: `BaseSnackBar.error` + validate field shake.

### 4.2 Signup / Forgot password / Confirm PIN

- Cùng pattern form `BaseScreen` + `CustomBlocResult` overlay.
- Transition slide từ login.

### 4.3 Profile

- `ProfileScreen` → `UpdateProfileScreen` (avatar, fields, save primary).

### 4.4 Settings

- Header user; brand dropdown; dark mode; biometric; FCM toggle.
- Hàng menu → privacy / support / feedback / about / FCM test.
- Logout → `context.go(AppRoutes.login)`.

---

## 5. Module nội dung hiện có

### 5.1 Tin tức

| Màn | UI |
|-----|-----|
| List | Search app bar, list card thumbnail + title + date |
| Detail | Hero image, title, body HTML/text, share |

### 5.2 Dược cổ truyền / Bài thuốc (`folk_medicine`)

| Màn | UI |
|-----|-----|
| Menu | Lưới / danh mục bài thuốc |
| List | Filter + list card; pull refresh; empty / error template |
| Detail | Header ảnh, công dụng, thành phần, cách dùng; nguồn tham chiếu |

**Tone UI:** ấm, tin cậy — dùng `secondary` app bar, card surface, typography rõ ràng (tiêu đề bài thuốc đậm).

### 5.3 Thư viện dược liệu (`herbal`)

| Màn | UI |
|-----|-----|
| Library | Tab dược liệu / tác giả |
| Detail | Ảnh, tên khoa học, mô tả, tags |

### 5.4 Mẹo vặt (`tip`)

| Màn | UI |
|-----|-----|
| List | SearchAppBar, tip cards |
| Detail | Nội dung mẹo, bước thực hiện, tương tác like/view (UserInteractionCubit) |

**Tone:** nhẹ, icon lightbulb trên home shortcut (vàng).

### 5.5 Tri thức / Bạn biết gì (`knowledge`)

- List bài tri thức y học phổ thông; card tương tự news; detail đọc dài.

### 5.6 Khám phá (`discovery`)

- Banner / sections; quick actions (trending, favorites, recent, bookmarks).
- `QuickActionScreen` theo `actionType` + title.
- Search: `SearchScreen` full-text đa nguồn.

### 5.7 Trạng thái dùng chung

- Loading: `LoadingTemplate` / `CustomBlocResult`.
- Empty: `EmptyData` + pull to refresh.
- Error: `ErrorTemplate` + retry `BaseButton`.

---

## 6. Module Thiệp (EventLab) — thiết kế UI

Module mới trong app, **không thay** shell nội dung. Bám mô hình Host–Template của EventLab: app chỉ render **preview** theo `templateId` + `eventData`, không nhúng từng design như màn Flutter riêng.

### 6.1 Nguyên tắc từ TEMPLATE-GUIDE

1. Mỗi mẫu = `templateId` (= `eventlab.template.json` id / Nest `templates.slug`).
2. Form editor sinh từ `slots.schema.json` (`TEXT`, `DATE`, `IMAGE`, `URL`, `ARRAY`, `THEME`…).
3. Preview nhận `{ templateId, …slots }`; theme qua `eventData.theme` / field `config` (color, font, size, display).
4. App không fork UI từng wedding template — dùng **WebView / preview API** hoặc native renderer đọc cùng contract.

### 6.2 Entry & IA

| Route đề xuất | Màn | Mục đích |
|---------------|-----|----------|
| `/invite` | `InviteHomeScreen` | “Thiệp của tôi” + CTA tạo mới |
| `/invite/templates` | `InviteCatalogScreen` | Lưới mẫu theo loại (cưới, sự kiện…) |
| `/invite/templates/:slug/preview` | `InviteTemplatePreviewScreen` | Xem thử sample + “Dùng mẫu” |
| `/invite/events/new?template=:slug` | `InviteEditorScreen` | Editor slot |
| `/invite/events/:id` | `InviteEditorScreen` | Sửa sự kiện đã lưu |
| `/invite/events/:id/guests` | `InviteGuestsScreen` | Khách mời / RSVP |
| `/invite/events/:id/share` | `InviteShareScreen` | Link, QR, copy, native share |

Home shortcut + Settings “Thiệp EventLab” → `/invite`.

### 6.3 Invite Home

**Layout**

1. App bar: “Thiệp” + icon tìm kiếm mẫu.
2. CTA full-width `BaseButton.primary`: “Tạo thiệp mới”.
3. Section “Đang soạn” / “Đã xuất bản”: list card (thumbnail preview, tên sự kiện, status chip `DRAFT` | `PUBLISHED`, ngày).
4. Empty: illustration + outline “Chọn mẫu thiệp”.

**Card sự kiện**

- Thumbnail 16:9 (frame điện thoại thu nhỏ hoặc cover IMAGE slot).
- Title = event title / tên cặp đôi.
- Trailing: menu (Sửa, Chia sẻ, Xóa — danger).

### 6.4 Catalog mẫu

**Layout**

- Filter chips: Tất cả | Cưới | Sự kiện | … (map `template.type`).
- Grid 2 cột: cover image, tên mẫu, badge loại, nút mắt “Xem thử”.
- Tap card → Preview; long-press / secondary → “Dùng mẫu”.

**Preview mẫu (bottom sheet hoặc full screen)**

- Phone frame giữa màn (tương tự landing `PhoneFrame`).
- Nội dung: WebView `demoUrl(slug)` **hoặc** native preview từ `GET template schema + sample`.
- Footer cố định: `outline` Đóng · `primary` Dùng mẫu này → Editor với `templateSlug`.

### 6.5 Editor sự kiện (trái tim module)

Bám UX `EventEditor` (eventlab-landing), rút gọn mobile:

**Cấu trúc màn**

```text
┌ AppBar: Quay lại | Tên sự kiện (editable) | Lưu
├ Segmented: Nội dung | Giao diện | Xem trước
├ Body theo tab
└ Bottom bar (khi draft): Xuất bản
```

#### Tab Nội dung

- Form **dynamic** từ schema `data` fields:
  - `TEXT` / `URL` → `BaseTextInput`
  - `DATE` → date picker sheet (`CustomDialogUtil.showDatePicker`)
  - `IMAGE` / gallery → picker + `BaseNetworkImage` preview
  - `ARRAY` / lines → list editor + “Thêm dòng” `BaseButton.outline`
  - Field `enabled` / `config.display == "0"` → ẩn
- Group theo `GROUPS` (nếu API có): accordion / section headers.
- Autosave debounce hoặc nút Lưu → snackbar success.

#### Tab Giao diện

- Theme preset chips (map `THEME_COLOR_PRESETS` / brand app).
- Toggle effects (hoa, confetti…) nếu schema có — `BaseCheckbox` / switch.
- Font / accent: dropdown hoặc color chips; ghi vào `eventData.theme` (CSS vars `--el-accent`… phía web preview).

#### Tab Xem trước

- Phone frame full width (max ~360 logical).
- Preview cập nhật khi đổi slot (debounce).
- Nút “Mở full màn hình” / “Mở link demo”.

**Validation**

- Field `required` → `BaseTextInput.validator` + chặn Publish.
- Publish fail → `BaseSnackBar.error`.

### 6.6 Share & khách mời

**Share**

- Link công khai (`inviteUrl(slug)`).
- QR lớn + lưu ảnh.
- `BaseButton`: Copy link, Share hệ thống, Mở trình duyệt.

**Guests (phase 2)**

- List khách + trạng thái RSVP.
- FAB / primary “Thêm khách”.
- Filter: Tất cả | Đã xác nhận | Từ chối.

### 6.7 Mapping API (tóm tắt)

| Hành động UI | API (EventLab / Nest) |
|--------------|------------------------|
| Catalog | List templates (+ type, cover) |
| Preview mẫu | Schema + sample / demo host |
| Tạo / cập nhật event | `createEvent` / `updateEvent` + `eventData` slots |
| Publish | `publishEvent` → public slug |
| Mở thiệp | `GET /public/events/:slug` (web hoặc in-app WebView) |

App **không** chứa Flutter widget riêng cho từng `wedding-*` template; chỉ truyền `templateId` + data vào host preview.

---

## 7. Bố cục & pattern UI theo loại màn

| Loại | Pattern |
|------|---------|
| Form auth | Center scroll, padding 24, brand title |
| List content | `BaseScreen` + SearchAppBar / filter + cards |
| Detail content | Hero media + body + interaction bar |
| Settings | Grouped rows, switches, brand dropdown |
| Thiệp catalog | 2-col grid + chips |
| Thiệp editor | Tab + dynamic form + sticky publish |
| Overlay | `LoadingTemplate`, dialog token, snackbar floating |

---

## 8. Trạng thái & feedback

- **Loading toàn màn:** `stateWidget: CustomBlocResult` trên `BaseScreen`.
- **Inline list loading:** `LoadingTemplate.inline` hoặc skeleton cards (thiệp catalog).
- **Thành công / lỗi ngắn:** `BaseSnackBar.success` / `.error`.
- **Xác nhận xóa thiệp / logout:** `CustomDialog` confirm (outline + primary/danger).

---

## 9. Lộ trình UI gợi ý

| Phase | Phạm vi UI |
|-------|------------|
| **P0** | Giữ shell + modules nội dung hiện tại; chuẩn hóa token / Base* |
| **P1** | Thiệp: Home list + Catalog + Preview WebView + Editor TEXT/DATE/IMAGE tối thiểu + Share link |
| **P2** | Editor đủ schema (ARRAY, THEME, effects); Guests/RSVP; deep link |
| **P3** | Offline draft; export ảnh thiệp; analytics tương tác |

---

## 10. Checklist thiết kế khi thêm màn mới

- [ ] Dùng `BaseScreen` / `BaseAppBar` / tokens — không hardcode `AppColors` nếu đã có token.
- [ ] Primary action = `BaseButtonType.primary`; hủy = `outline` / `text`.
- [ ] Có empty / loading / error.
- [ ] Đăng ký `AppRoutes` + transition (fade list, slide detail).
- [ ] Module thiệp: field sinh từ schema, không hardcode form theo một mẫu cưới.
- [ ] Preview thiệp luôn gắn `templateId` đúng registry EventLab.

---

## 11. Tham chiếu

| Nguồn | Đường dẫn |
|-------|-----------|
| Template host model | `templates/TEMPLATE-GUIDE.md` |
| Contract / slots / theme | `templates/TEMPLATE-CONTRACT.md` |
| Landing editor UX | `eventlab-landing/components/editor/EventEditor.tsx` |
| App router | `lib/app/router/app_router.dart` |
| Tokens | `lib/core/theme/app_color_tokens.dart` |
| Base widgets | `lib/core/widgets/` |

---

**Tóm lại:** `codebase_app` là shell đa module (dược cổ truyền, mẹo vặt, tin tức, thư viện…). **Tạo thiệp** là một module ngang hàng, UI bám contract EventLab (catalog → editor slot → preview theo `templateId`), dùng chung design system Base* và go_router.
