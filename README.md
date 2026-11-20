# VietVerify Releases — Kênh Phát hành & Tự động Cập nhật Chính thức

Kho lưu trữ này chỉ chứa **gói cài đặt phát hành (Windows MSI / Portable ZIP)**, tệp kiểm tra toàn vẹn `SHA256SUMS.txt` và **tệp cấu hình kênh cập nhật (`channels/*.json`)** cho bộ ứng dụng desktop **VietVerify**. Không chứa mã nguồn ứng dụng.

## Kênh tự động cập nhật (Auto-Update Channels)

| Ứng dụng | Kênh Manifest JSON | Trang phát hành |
|---|---|---|
| **VietVeriGrid** (Bảng tính) | [`channels/vietverigrid.json`](https://raw.githubusercontent.com/ducpc2012s/vietverify-releases/main/channels/vietverigrid.json) | [Releases (tag `vietverigrid-v*`)](https://github.com/ducpc2012s/vietverify-releases/releases) |
| **VietVeriWord** (Soạn thảo văn bản) | [`channels/vietveriword.json`](https://raw.githubusercontent.com/ducpc2012s/vietverify-releases/main/channels/vietveriword.json) | [Releases (tag `vietveriword-v*`)](https://github.com/ducpc2012s/vietverify-releases/releases) |
| **VietVeriCAD** (Bản vẽ kỹ thuật CAD) | [`channels/vietvericad.json`](https://raw.githubusercontent.com/ducpc2012s/vietverify-releases/main/channels/vietvericad.json) | [Releases (tag `vietvericad-v*`)](https://github.com/ducpc2012s/vietverify-releases/releases) |

## Cơ chế bảo mật cập nhật trên máy trạm (Client Auto-Update)

1. Ứng dụng kiểm tra tệp JSON tương ứng trong `channels/<app>.json` qua **HTTPS** (chỉ cho phép tên miền GitHub / `vietverify.vn`).
2. So sánh phiên bản SemVer giữa bản đang cài và bản mới nhất.
3. Khi người dùng chọn **Tải & cài đặt ngay**, ứng dụng tải gói `.msi` về thư mục tạm và **xác thực mã băm SHA-256** khớp tuyệt đối với manifest trước khi cho phép cài đặt.
4. Khi người dùng nhấn **Khởi động lại để cài đặt**, ứng dụng hỏi lưu các tài liệu chưa lưu, đóng an toàn, chạy `msiexec /i <file>.msi /qb /norestart` để nâng cấp đè cùng `UpgradeCode`, và tự động khởi động lại phiên bản mới.

## Quy trình phát hành phiên bản mới (dành cho quản trị viên)

### Cách 1: Tự động hoàn toàn qua GitHub Actions (Khuyến nghị)
1. Trong kho mã nguồn riêng (`vietverigrid`, `vietveriword`, hoặc `vietvericad`), tăng `version` trong `Cargo.toml` gốc.
2. Commit và gắn thẻ phiên bản:
   ```bash
   git commit -am "release: v0.19.2"
   git tag v0.19.2
   git push origin main --tags
   ```
3. Workflow `Release Windows MSI` tự động biên dịch bản static-CRT Windows x64 MSI, tính SHA-256, tạo GitHub Release tại kho này và cập nhật `channels/<app>.json`.

### Cách 2: Phát hành từ máy cục bộ
```powershell
pwsh scripts/publish-release.ps1 `
  -AppSlug vietverigrid -AppName VietVeriGrid -Version 0.19.2 `
  -MsiPath "..\gridcraft\dist\release\VietVeriGrid-0.19.2-windows-x64.msi" `
  -ZipPath "..\gridcraft\dist\release\VietVeriGrid-0.19.2-windows-x64-portable.zip" `
  -Notes "Cải thiện hiệu năng và sửa lỗi."
```
