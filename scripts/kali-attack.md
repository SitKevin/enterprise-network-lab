# Kiểm thử tấn công từ Kali Linux

Máy tấn công là **Kali Linux (VM trên VMware)** gắn 2 card mạng, đóng đồng thời 2 vai:
kẻ tấn công từ **ngoài Internet** (WAN) và kẻ tấn công **nội bộ** trong VLAN Office.

> ⚠️ Chỉ thực hiện trên lab của chính mình (môi trường ảo, cô lập). Không áp dụng ra hệ thống khác.

## 1. Bắc cầu Kali vào VLAN Office

Mục tiêu: cho Kali một chân nằm trong VLAN 10 (Office) để đánh thẳng tới server nội bộ.

1. Trong VMware, tạo một **VMnet host-only** (ví dụ `VMnet2`), tắt DHCP của nó.
2. Thêm card mạng thứ 2 cho **EVE VM** và cho **Kali**, cả hai trỏ vào `VMnet2`.
3. Trên EVE (console), kích hoạt bridge `pnet1` chứa `eth1`:
   ```
   ip link set eth1 up
   brctl addif pnet1 eth1
   ip link set pnet1 up
   ```
4. Trong EVE, thêm node **Cloud1** và nối vào **ASW01 cổng e1/1**, đặt cổng này access VLAN 10:
   ```
   interface e1/1
    switchport mode access
    switchport access vlan 10
    no shutdown
   ```
5. Trên Kali: `eth0` = WAN (NAT), `eth1` = VLAN 10. `eth1` nhận IP `10.10.10.3`
   qua DHCP relay (chứng minh đường từ VLAN 10 → core → FW → server thông suốt).
   Thêm route tới subnet server:
   ```
   sudo ip route add 10.30.30.0/29 via 10.10.10.1 dev eth1
   ```

## 2. Kịch bản A — Quét port từ ngoài (WAN)

```bash
sudo nmap -sS -p 1-1000 192.168.196.128
```
FW chặn gần hết port (filtered), chỉ còn các cổng quản trị của chính FortiGate.
→ Chứng minh biên mạng được khóa. (Phát hiện: nên đóng cổng quản trị trên WAN.)

## 3. Kịch bản B — Quét server từ nội bộ

```bash
sudo nmap -sS -p 1-1000 10.30.30.2
```
Chỉ các port dịch vụ AD/DNS/SMB được policy cho phép là mở (53, 88, 135, 389, 445,
464, 3389); phần còn lại bị chặn → least privilege.

## 4. Kịch bản C — Dò mật khẩu SMB (brute force)

```bash
cat > pass.txt <<EOF
123456
Password1
Welcome1
Admin@123
Qwerty123
Summer2026
Letmein1
P@ssw0rd
Spring2026
Hunter2
EOF

nxc smb 10.30.30.2 -u an.nguyen -p pass.txt
```
Mỗi lần sai sinh Windows Event 4625 trên SRV01 → agent → Wazuh. Wazuh tương quan
nhiều lần sai thành cảnh báo **"Multiple Windows Logon Failures"**. FortiGate không
thấy gì vì đây là traffic SMB hợp lệ tới cổng được phép.

## Điều kiện để Wazuh phát hiện được

Phải bật audit **Failure** trên SRV01 trước, nếu không Windows không ghi Event 4625:
```powershell
auditpol /set /subcategory:"Logon" /success:enable /failure:enable
auditpol /set /subcategory:"Credential Validation" /success:enable /failure:enable
```

## Lưu ý môi trường

Cài WSL/Hyper-V trên Windows sẽ làm EVE-NG mất nested virtualization (FortiGate/Windows
Server không chạy). Dùng Kali bản VMware (không cần Hyper-V), và nếu đã lỡ bật thì tắt:
`bcdedit /set hypervisorlaunchtype off` rồi reboot.
