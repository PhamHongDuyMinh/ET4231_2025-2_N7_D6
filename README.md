# Mô Phỏng Định Tuyến Distance Vector (Distance Vector Routing)

**Môn học:** ET4231 – Mạng Máy Tính  
**Học kỳ:** 2025-2  
**Đề số:** 6  
**Tên đề tài:** Lập trình mô phỏng mô hình định tuyến sử dụng Vector khoảng cách

---

## Giới thiệu

Chương trình mô phỏng thuật toán **Distance Vector Routing (DVR)** – một trong hai thuật toán định tuyến phân tán nền tảng trong mạng máy tính. Mỗi router chỉ biết thông tin cục bộ (chi phí đến láng giềng trực tiếp) và trao đổi bảng định tuyến với nhau để dần hội tụ về trạng thái tối ưu toàn mạng.

Chương trình được viết bằng **MATLAB**, bao gồm:
- Mô phỏng thuật toán Bellman-Ford phân tán
- Mô phỏng hiện tượng **Count-to-Infinity**
- Cơ chế chống Count-to-Infinity: **Split Horizon** và **Poisoned Reverse**
- Mô phỏng **Link Failure** và quá trình phục hồi định tuyến
- Visualization: topology graph, convergence chart, DV heatmap

---

## Cấu trúc thư mục

```
ET4231_2025-2_N7_D6/
│
├── Source/
│   ├── main.m                  % Chương trình chính – menu tương tác
│   ├── run_tests.m             % Chạy tự động tất cả test, sinh Result/ và Images/
│   ├── demo_auto.m             % Demo nhanh không cần input
│   │
│   ├── dvr_init.m              % Khởi tạo bảng DV và Next-Hop
│   ├── dvr_update.m            % Một bước Bellman-Ford phân tán
│   ├── dvr_run.m               % Vòng lặp hội tụ, lưu lịch sử
│   ├── dvr_get_path.m          % Truy vết đường đi ngắn nhất
│   ├── dvr_print_table.m       % In bảng định tuyến
│   ├── dvr_print_paths.m       % In tất cả shortest paths
│   ├── dvr_visualize.m         % Vẽ topology mạng
│   ├── dvr_plot_convergence.m  % Đồ thị quá trình hội tụ
│   ├── dvr_plot_dv_heatmap.m   % Heatmap Distance Vector
│   │
│   ├── scenario_chain.m        % Topology chuỗi thẳng 3 node
│   ├── scenario_diamond.m      % Topology hình thoi 4 node
│   ├── scenario_mesh5.m        % Partial mesh 5 node
│   ├── scenario_star.m         % Hình sao 5 node
│   └── scenario_6node.m        % Mạng 6 node
│
├── Result/
│   ├── CountToInfinity_WithDVupdate/
│   ├── LessOneLinkFailure/
│   ├── MultipleLinkFailure/
│   ├── PoisonedReverse/
│   └── SplitHorizon/
│
├── Images/
│   ├── Distribution_FF.fig     % Normal (không dùng SH/PR)
│   ├── Distribution_TF.fig     % Split Horizon
│   └── Distribution_FT.fig     % Poisoned Reverse
│
├── .gitignore
└── README.md
```

---

## Hướng dẫn chạy

**Yêu cầu:** MATLAB R2016b trở lên (không cần Toolbox bổ sung)

```matlab
% Chạy menu tương tác
cd 'đường_dẫn_đến/Source'
main

% Chạy demo tự động
demo_auto

% Sinh toàn bộ kết quả test
run_tests
```

---

## Lý Thuyết

### 1. Distance Vector Routing

Mỗi router duy trì một **Distance Vector** – bảng ước lượng chi phí tốt nhất đến tất cả các đích. Cập nhật theo công thức **Bellman-Ford**:

```
D_x(y) = min over v in N(x) { cost(x,v) + D_v(y) }
```

H��i tụ khi không router nào thay đổi bảng sau một vòng trao đổi.

### 2. Count-to-Infinity

```
Topology: 0─(1)─1─(1)─2   Link 1─2 bị đứt

Iter 1: Router 1 nghĩ "qua 0: 1+2=3"
Iter 2: Router 0 nghĩ "qua 1: 1+3=4"
Iter 3: Router 1 nghĩ "qua 0: 1+4=5"
...→ cost tăng đến ∞
```

### 3. Split Horizon

Router không quảng bá route ngược lại neighbor đã cung cấp route đó.

### 4. Poisoned Reverse

Quảng bá route đó với cost = ∞ – mạnh hơn Split Horizon, loại bỏ vòng lặp 2-node.

### 5. So sánh DVR và Link State

| Tiêu chí | Distance Vector | Link State |
|---|---|---|
| Thông tin router | Chỉ biết láng giềng | Biết toàn topology |
| Thuật toán | Bellman-Ford | Dijkstra |
| Hội tụ | Chậm hơn | Nhanh hơn |
| Ví dụ thực tế | RIP | OSPF |

---

## Các kịch bản test

| Thư mục | Mô tả |
|---|---|
| `CountToInfinity_WithDVupdate` | CTI trên 3 mode: Normal, Split Horizon, Poisoned Reverse |
| `LessOneLinkFailure` | Ngắt 1 link, mạng tìm đường thay thế |
| `MultipleLinkFailure` | Ngắt 2 link đồng thời |
| `SplitHorizon` | So sánh Normal vs Split Horizon |
| `PoisonedReverse` | So sánh Split Horizon vs Poisoned Reverse |

---

## Tài liệu tham khảo

1. Kurose, J. F. & Ross, K. W. (2021). *Computer Networking: A Top-Down Approach* (8th ed.). Pearson.
2. Tanenbaum, A. S. (2011). *Computer Networks* (5th ed.). Prentice Hall.
3. RFC 2453 – *RIP Version 2*. IETF, 1998.
4. Bellman, R. (1958). On a routing problem. *Quarterly of Applied Mathematics*, 16(1).
