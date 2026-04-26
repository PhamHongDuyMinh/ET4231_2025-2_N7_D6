# Distance Vector Routing — Mô Phỏng MATLAB

**ET4231 · Mạng Máy Tính · 2025-2 · Đề số 6**

> Mô phỏng thuật toán **Distance Vector Routing** với Bellman-Ford phân tán,  
> bao gồm **Count-to-Infinity**, **Split Horizon**, và **Poisoned Reverse**.

---

## Nâng cấp so với phiên bản gốc

| Hạng mục | Phiên bản gốc | Phiên bản nâng cấp |
|---|---|---|
| Kiến trúc | Script đơn | Modular: mỗi hàm một file `.m` |
| Split Horizon | Chưa có | ✓ Có |
| Poisoned Reverse | Chưa có | ✓ Có (đúng phía sender) |
| Count-to-Infinity | Quan sát thủ công | ✓ Demo tự động + so sánh 3 mode |
| Link Failure | Ngẫu nhiên | ✓ Thủ công + cập nhật state đúng |
| Đồ thị | Plot cơ bản | Topology graph, Convergence chart, DV Heatmap |
| Menu | Không | ✓ Menu tương tác đầy đủ |
| Demo | Không | ✓ `demo_auto.m` — chạy không cần input |
| Topology | 1 loại | 5 topology mẫu + custom |
| Lịch sử DV | Không lưu | ✓ Lưu snapshot mỗi iter (history 3D) |

---

## Cài đặt & Chạy

**Yêu cầu:** MATLAB R2016b+ (dùng `graph` object có sẵn)

```matlab
% Trong MATLAB, cd vào thư mục Source:
cd path/to/DVR_Simulation/Source

% Chạy menu tương tác:
main

% Hoặc demo tự động (không cần input):
demo_auto
```

---

## Cấu trúc file

```
Source/
│
├── main.m                  % Entry point – menu tương tác 5 chức năng
│
├── dvr_init.m              % Khởi tạo DV và NH từ ma trận chi phí
├── dvr_update.m            % Một bước Bellman-Ford phân tán (+ SH/PR)
├── dvr_run.m               % Vòng lặp đến hội tụ, lưu history 3D
├── dvr_get_path.m          % Truy vết đường đi theo next-hop
│
├── dvr_print_table.m       % In bảng định tuyến ra Command Window
├── dvr_print_paths.m       % In tất cả shortest paths
├── dvr_visualize.m         % Vẽ topology (MATLAB graph object)
├── dvr_plot_convergence.m  % Đồ thị cost theo iteration
├── dvr_plot_dv_heatmap.m   % Heatmap DV qua các iteration
│
├── scenario_chain.m        % Topology chuỗi 3 node
├── scenario_diamond.m      % Topology hình thoi 4 node
├── scenario_mesh5.m        % Partial mesh 5 node
├── scenario_star.m         % Hình sao 5 node
├── scenario_6node.m        % Mạng 6 node
│
└── demo_auto.m             % Chạy tự động tất cả kịch bản
```

---

## Lý Thuyết

### Distance Vector Routing

Mỗi router **không biết topology toàn mạng**. Chỉ biết:
- Chi phí đến **láng giềng trực tiếp**  
- **Distance Vector** nhận được từ láng giềng

**Công thức Bellman-Ford:**
```
D_x(y) = min over v∈N(x) { cost(x,v) + D_v(y) }
```

### Count-to-Infinity

```
Topology: 0─(1)─1─(1)─2   Link 1─2 đứt

Trước: cost(0→2)=2, cost(1→2)=1
Iter 1: 1 nghĩ "qua 0: 1+2=3"
Iter 2: 0 nghĩ "qua 1: 1+3=4"
Iter 3: 1 nghĩ "qua 0: 1+4=5"
...→ ∞
```

### Split Horizon
Router **không quảng bá** route ngược lại neighbor đã cung cấp route đó.

### Poisoned Reverse
Quảng bá route đó với **cost = ∞** — mạnh hơn Split Horizon, loại bỏ vòng 2-node.

---

## Tài liệu tham khảo

- Kurose & Ross — *Computer Networking: A Top-Down Approach* (8th ed.), Ch. 5
- Tanenbaum — *Computer Networks* (5th ed.), Sec. 5.2  
- RFC 2453 — RIP Version 2
