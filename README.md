# Enterprise Network Lab

Lab mô phỏng hạ tầng mạng doanh nghiệp nhỏ, dựng trên **EVE-NG** + **VMware Workstation**, phục vụ kỳ thực tập. Mục tiêu: triển khai một hệ thống có phân vùng (VLAN), định tuyến, tường lửa next-gen, dịch vụ hạ tầng Windows, và giám sát an ninh (SIEM).

## Kiến trúc

```
Internet
   │
 [FortiGate FW01]        ── zone: WAN / INSIDE / SERVER
   │ 10.1.0.0/29 (static)
 [CSW01] ═══ OSPF Area 0 ═══ [CSW02] ── PC03 (VLAN 30)
   │                10.2.0.0/30
 [ASW01] [ASW02]
   │        │
 PC01     PC02
 (VLAN10) (VLAN20)        + ADMIN (VLAN99)

 [SRV01]  Windows Server 2019 Core — AD DS, DNS, DHCP, File Server (zone SERVER)
 [WAZUH01] Wazuh SIEM (VMware, nhận log từ FW + agent trên SRV01)
 [KALI]    Máy tấn công (VMware, 2 card: WAN + VLAN Office)
```

## Thành phần & công nghệ

| Lớp | Thiết bị | Công nghệ |
|---|---|---|
| Tường lửa | FortiGate VM (FortiOS 7.6) | Zone, policy, NAT/PAT, IPS, Web Filter, App Control, syslog |
| Lõi | 2× Cisco IOL L3 (CSW01/02) | VLAN, SVI, routed port, LACP, STP root, **OSPF**, static route, ACL |
| Truy cập | 2× Cisco IOL L2 (ASW01/02) | Access/trunk, LACP, PortFast, BPDU Guard |
| Máy chủ | Windows Server 2019 Core | AD DS, DNS, DHCP (+ relay), File Server (phân quyền theo group) |
| SIEM | Wazuh 4.14 (all-in-one) | Thu log FW (syslog) + agent Windows, phát hiện brute force |
| Tấn công | Kali Linux (VMware) | nmap (port scan), netexec (brute force SMB) |

## Tính năng bảo mật chính

- **Phân vùng VLAN**: Office / Guest / MGMT / Server tách biệt.
- **ACL chặn Guest** truy cập các vùng nội bộ (defense in depth cùng FW).
- **Firewall policy theo zone** + implicit deny, least privilege (chỉ mở đúng service cần).
- **Security profile**: IPS, Web Filter (chặn URL), Application Control (chặn P2P/Proxy).
- **File Server 2 lớp quyền**: Share + NTFS theo group AD.
- **SIEM**: tương quan sự kiện, phát hiện đăng nhập sai nhiều lần và thay đổi audit policy.

## Tài liệu

- 📄 [Tài liệu triển khai chi tiết](docs/Tai-lieu-trien-khai.pdf) — thiết kế, cấu hình từng thiết bị, kết quả kiểm thử (24 test case) và ảnh minh chứng.
- 📘 [Walkthrough quy trình thực hiện](docs/Walkthrough-Trien-khai.pdf) — các bước triển khai theo trình tự 8 giai đoạn, kèm ảnh.
- 📝 [Hướng dẫn kiểm thử tấn công từ Kali](scripts/kali-attack.md) — bắc cầu Kali vào VLAN Office + 3 kịch bản tấn công.

## Cấu trúc repo

```
├── configs/
│   ├── switches/        # Cấu hình Cisco (đã xóa mật khẩu)
│   └── firewall/        # Mô tả thiết kế FortiGate (không kèm backup chứa secret)
├── server/              # Script PowerShell dựng AD/DNS/DHCP/File Server
├── scripts/             # attack-test.ps1 (mô phỏng local) + kali-attack.md (tấn công thật)
├── diagrams/            # Sơ đồ Visio + ảnh topology
├── docs/                # Tài liệu triển khai + walkthrough (PDF)
└── ip-planning.md       # Bảng quy hoạch IP / VLAN
```

## Hạn chế đã biết (license trial)

FortiGate VM bản trial giới hạn **1 CPU, 2 GB RAM, tối đa 3 interface / 3 policy / 3 route**. Vì vậy:
- Gộp 7 policy thiết kế thành 3 policy lab.
- Gom route nội bộ thành 1 route tổng hợp `10.0.0.0/8`.
- Wazuh đặt ở mạng quản trị phía WAN thay vì zone SOC riêng (port4).

Thiết kế đầy đủ (FW nối 2 core, 7 policy, zone SOC) được mô tả trong `docs/`.

## Trạng thái

- [x] Thiết kế, IP planning, topology
- [x] Switch: VLAN, trunk/LACP, SVI, SSH, DHCP relay, ACL
- [x] Firewall: interface, route, policy, NAT, security profile
- [x] Server: AD, DNS, DHCP, File Server
- [x] OSPF (CSW01 ↔ CSW02)
- [x] SIEM Wazuh: thu log FW + agent Windows
- [x] Kịch bản tấn công từ Kali (quét WAN, quét nội bộ, brute force SMB)
- [x] Tài liệu triển khai + walkthrough
- [ ] Sơ đồ Visio bản hoàn chỉnh (đang bổ sung vào `diagrams/`)
