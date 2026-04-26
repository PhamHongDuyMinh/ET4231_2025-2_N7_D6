% =========================================================================
% main.m  –  Distance Vector Routing Simulation
% Môn: Mạng Máy Tính (ET4231) – 2025-2 – Đề số 6
%
% Cách chạy: mở MATLAB, cd vào thư mục Source, gõ >> main
%
% Cấu trúc file:
%   main.m              – Menu chính (file này)
%   dvr_init.m          – Khởi tạo mạng (ma trận chi phí)
%   dvr_update.m        – Một vòng lặp Bellman-Ford phân tán
%   dvr_run.m           – Chạy đến hội tụ, trả về lịch sử
%   dvr_get_path.m      – Truy vết đường đi theo next-hop
%   dvr_visualize.m     – Vẽ topology + bảng DV
%   dvr_plot_convergence.m – Đồ thị quá trình hội tụ
%   dvr_print_table.m   – In bảng định tuyến ra Command Window
%   scenario_*.m        – Các kịch bản topology mẫu
% =========================================================================

clc; clear; close all;

fprintf('\n');
fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║   Distance Vector Routing  –  Mô phỏng nâng cao         ║\n');
fprintf('║   ET4231 Mạng Máy Tính · 2025-2 · Đề số 6               ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n');

while true
    fprintf('\n  MENU CHÍNH\n');
    fprintf('  ─────────────────────────────────────────────\n');
    fprintf('  [1] Simulation cơ bản (topology tùy chọn)\n');
    fprintf('  [2] Demo Count-to-Infinity (so sánh 3 mode)\n');
    fprintf('  [3] Link Failure thủ công\n');
    fprintf('  [4] Nhập topology tùy chỉnh\n');
    fprintf('  [5] Tóm tắt lý thuyết DVR\n');
    fprintf('  [0] Thoát\n\n');

    choice = input('  → Nhập lựa chọn: ', 's');
    choice = strtrim(choice);

    switch choice
        case '1', menu_basic();
        case '2', menu_count_to_infinity();
        case '3', menu_link_failure();
        case '4', menu_custom_topology();
        case '5', menu_theory();
        case '0'
            fprintf('\n  Tạm biệt!\n\n');
            break;
        otherwise
            fprintf('  Lựa chọn không hợp lệ.\n');
    end
end

% =========================================================================
%  HÀM CON – CÁC MỤC MENU
% =========================================================================

function menu_basic()
    clc;
    fprintf('\n  ── Chọn Topology ──\n');
    fprintf('  [1] Chuỗi thẳng 3 node:  0─(1)─1─(1)─2\n');
    fprintf('  [2] Hình thoi 4 node\n');
    fprintf('  [3] Partial mesh 5 node\n');
    fprintf('  [4] Mạng hình sao 5 node\n');
    fprintf('  [5] Mạng 6 node\n\n');

    t = input('  → Chọn topology: ', 's');
    [C, labels] = pick_topology(t);
    if isempty(C), fprintf('  Không hợp lệ.\n'); return; end

    [use_sh, use_pr, mode_name] = pick_mode();

    fprintf('\n  Đang chạy: mode = %s\n', mode_name);
    [DV, NH, history, conv_iter] = dvr_run(C, use_sh, use_pr, 50);

    if conv_iter > 0
        fprintf('  ✓ Hội tụ sau %d iteration(s).\n', conv_iter);
    else
        fprintf('  ⚠ KHÔNG hội tụ trong %d iterations!\n', size(history,3));
    end

    dvr_print_table(DV, NH, labels);
    dvr_print_paths(NH, C, labels);

    % Vẽ
    figure('Name', sprintf('Topology – %s', mode_name), 'NumberTitle','off');
    dvr_visualize(C, labels, [], []);
    title(sprintf('Topology | Mode: %s', mode_name));

    figure('Name', 'Convergence', 'NumberTitle','off');
    dvr_plot_convergence(history, labels, ...
        sprintf('Quá trình hội tụ | Mode: %s', mode_name));

    input('\n  [Enter] để tiếp tục...\n', 's');
end % menu_basic

% ─────────────────────────────────────────────────────────────────────────

function menu_count_to_infinity()
    clc;
    fprintf('\n  ── Demo Count-to-Infinity ──\n');
    fprintf('  Topology: 0─(1)─1─(1)─2  |  Link 1─2 sẽ bị đứt sau hội tụ\n');
    fprintf('  So sánh: Normal vs Split Horizon vs Poisoned Reverse\n\n');

    C0 = scenario_chain();
    labels = {'0','1','2'};
    modes = {'Normal', 'Split Horizon', 'Poisoned Reverse'};
    use_sh_arr = [false, true,  true ];
    use_pr_arr = [false, false, true ];

    figure('Name','Count-to-Infinity','NumberTitle','off', ...
           'Position', [100 100 1100 400]);

    C_fail = C0;
    C_fail(2,3) = Inf; C_fail(3,2) = Inf;

    for m = 1:3
        % Phase 1: hội tụ ban đầu
        [~, NH1, ~, c1] = dvr_run(C0, use_sh_arr(m), use_pr_arr(m), 20);

        % Phase 2: tiếp tục sau link failure (truyền NH từ phase 1)
        [~, ~, hist2, c2] = dvr_run(C_fail, use_sh_arr(m), use_pr_arr(m), ...
                                     60, NH1);

        % cost(router 1 → router 3) = cost(0→2) theo 0-based
        costs = squeeze(hist2(1, 3, :));
        costs(isinf(costs)) = NaN;

        subplot(1,3,m);
        iters = 0:length(costs)-1;
        plot(iters, costs, 'b-o', 'LineWidth', 1.8, 'MarkerSize', 4);
        hold on;
        % xline chỉ có từ R2018b, dùng plot thay thế cho tương thích
        yl = ylim;
        plot([0 0], [0 max(yl)*1.1], 'r--', 'LineWidth', 1.5);
        text(0.3, max(yl)*0.9, 'Link Failure', 'Color','red', 'FontSize',8);
        hold off;
        xlabel('Iteration'); ylabel('cost(0 \rightarrow 2)');
        title(modes{m}); grid on;

        if c2 > 0
            status = sprintf('Hội tụ tại iter %d', length(costs)-1);
        else
            status = 'KHÔNG hội tụ (CTI!)';
        end
        fprintf('  [%s] hội tụ lần 1: %d iter | %s\n', modes{m}, c1, status);
    end

    sgtitle('Count-to-Infinity: So sánh 3 mode', 'FontSize', 13);
    input('\n  [Enter] để tiếp tục...\n', 's');
end % menu_count_to_infinity

% ─────────────────────────────────────────────────────────────────────────

function menu_link_failure()
    clc;
    fprintf('\n  ── Link Failure Thủ Công ──\n');
    fprintf('  [1] Chuỗi 3 node\n');
    fprintf('  [2] Hình thoi 4 node\n');
    fprintf('  [3] Partial mesh 5 node\n\n');

    t = input('  → Chọn topology: ', 's');
    [C, labels] = pick_topology(t);
    if isempty(C), fprintf('  Không hợp lệ.\n'); return; end

    [use_sh, use_pr, mode_name] = pick_mode();
    n = size(C,1);

    % Phase 1: hội tụ
    fprintf('\n  [Phase 1] Chạy đến hội tụ...\n');
    [DV, NH, hist1, c1] = dvr_run(C, use_sh, use_pr, 50);
    fprintf('  ✓ Hội tụ sau %d iterations.\n', c1);
    dvr_print_table(DV, NH, labels);

    % Liệt kê link
    fprintf('\n  Danh sách link hiện có:\n');
    idx = 0;
    links = [];
    for i = 1:n
        for j = i+1:n
            if C(i,j) < Inf
                idx = idx + 1;
                links(end+1, :) = [i, j]; %#ok
                fprintf('  [%d] Link %s─%s  cost=%g\n', idx-1, ...
                    labels{i}, labels{j}, C(i,j));
            end
        end
    end

    fail_idx = str2double(input('\n  → Chọn link để ngắt (số thứ tự): ','s'));
    if isnan(fail_idx) || fail_idx < 0 || fail_idx >= size(links,1)
        fprintf('  Không hợp lệ.\n'); return;
    end

    a = links(fail_idx+1, 1);
    b = links(fail_idx+1, 2);

    % Phase 2: link failure
    C_fail = C;
    C_fail(a,b) = Inf; C_fail(b,a) = Inf;
    fprintf('\n  ⚡ Link %s─%s đã bị đứt!\n', labels{a}, labels{b});

    fprintf('\n  [Phase 2] Chạy sau link failure...\n');
    [DV2, NH2, hist2, c2] = dvr_run(C_fail, use_sh, use_pr, 80, NH);

    if c2 > 0
        fprintf('  ✓ Hội tụ lại sau %d iterations.\n', c2);
    else
        fprintf('  ⚠ KHÔNG hội tụ – Count-to-Infinity!\n');
    end
    dvr_print_table(DV2, NH2, labels);
    dvr_print_paths(NH2, C_fail, labels);

    % Vẽ topology trước và sau
    figure('Name','Link Failure','NumberTitle','off');
    subplot(1,2,1);
    dvr_visualize(C, labels, [], []);
    title('Trước failure');

    subplot(1,2,2);
    dvr_visualize(C_fail, labels, [a b], []);
    title(sprintf('Sau failure: link %s─%s đứt', labels{a}, labels{b}));

    % Vẽ convergence so sánh
    figure('Name','Convergence before vs after','NumberTitle','off');
    subplot(1,2,1);
    dvr_plot_convergence(hist1, labels, 'Trước failure');
    subplot(1,2,2);
    dvr_plot_convergence(hist2, labels, 'Sau failure');

    input('\n  [Enter] để tiếp tục...\n', 's');
end % menu_link_failure

% ─────────────────────────────────────────────────────────────────────────

function menu_custom_topology()
    clc;
    fprintf('\n  ── Nhập Topology Tùy Chỉnh ──\n');
    n_str = input('  Số router (2-10): ', 's');
    n = str2double(n_str);
    if isnan(n) || n < 2 || n > 10
        fprintf('  Không hợp lệ.\n'); return;
    end
    n = floor(n);

    labels = arrayfun(@(x) num2str(x-1), 1:n, 'UniformOutput', false);
    C = inf(n);
    for i = 1:n, C(i,i) = 0; end

    fprintf('  Nhập link: <a> <b> <cost>  (node đánh số từ 0)\n');
    fprintf('  Nhập dòng trống để kết thúc.\n\n');

    while true
        raw = input('  > ', 's');
        if isempty(strtrim(raw)), break; end
        parts = strsplit(strtrim(raw));
        if numel(parts) < 3
            fprintf('  ✗ Thiếu thông tin. Ví dụ: 0 1 5\n'); continue;
        end
        a = str2double(parts{1}) + 1;
        b = str2double(parts{2}) + 1;
        cost = str2double(parts{3});
        if any(isnan([a b cost])) || a < 1 || a > n || b < 1 || b > n || cost <= 0
            fprintf('  ✗ Giá trị không hợp lệ.\n'); continue;
        end
        C(a,b) = cost; C(b,a) = cost;
        fprintf('  ✓ Đã thêm link %s─%s cost=%g\n', labels{a}, labels{b}, cost);
    end

    if all(all(isinf(C) | C == 0))
        fprintf('  Không có link. Hủy.\n'); return;
    end

    [use_sh, use_pr, mode_name] = pick_mode();

    fprintf('\n  Đang chạy [%s]...\n', mode_name);
    [DV, NH, history, conv_iter] = dvr_run(C, use_sh, use_pr, 60);

    if conv_iter > 0
        fprintf('  ✓ Hội tụ sau %d iterations.\n', conv_iter);
    else
        fprintf('  ⚠ Không hội tụ!\n');
    end

    dvr_print_table(DV, NH, labels);
    dvr_print_paths(NH, C, labels);

    figure('Name','Custom Topology','NumberTitle','off');
    subplot(1,2,1); dvr_visualize(C, labels, [], []);
    title(sprintf('Topology [%s]', mode_name));
    subplot(1,2,2); dvr_plot_convergence(history, labels, 'Convergence');

    input('\n  [Enter] để tiếp tục...\n', 's');
end

% ─────────────────────────────────────────────────────────────────────────

function menu_theory()
    clc;
    fprintf([...
    '\n  ─────────────────────────────────────────────────────────\n'...
    '  LÝ THUYẾT – Distance Vector Routing (DVR)\n'...
    '  ─────────────────────────────────────────────────────────\n\n'...
    '  1. NGUYÊN LÝ:\n'...
    '     Mỗi router CHỈ biết chi phí đến các láng giềng trực tiếp.\n'...
    '     Router định kỳ trao đổi "distance vector" với láng giềng.\n'...
    '     Công thức Bellman-Ford:\n'...
    '       D_x(y) = min_v { cost(x,v) + D_v(y) }\n\n'...
    '  2. HỘI TỤ:\n'...
    '     Sau mỗi vòng trao đổi, router cập nhật bảng định tuyến.\n'...
    '     Hội tụ khi không còn router nào thay đổi bảng.\n\n'...
    '  3. COUNT-TO-INFINITY:\n'...
    '     Chuỗi 0─B─C, link B─C đứt:\n'...
    '       B: "qua A tới C: 1+2=3" → A: "qua B: 1+3=4" → ...\n'...
    '     Cost tăng từng bước đến ∞.\n\n'...
    '  4. SPLIT HORIZON:\n'...
    '     Không quảng bá route ngược lại node đã cung cấp.\n'...
    '     Giảm nhẹ CTI nhưng không triệt để.\n\n'...
    '  5. POISONED REVERSE:\n'...
    '     Quảng bá route đó với cost = ∞.\n'...
    '     Mạnh hơn, loại bỏ vòng lặp 2-node.\n\n'...
    '  6. DVR vs LINK STATE:\n'...
    '     DVR : thông tin cục bộ, đơn giản, hội tụ chậm.\n'...
    '     LSR : thông tin toàn cục (Dijkstra), hội tụ nhanh,\n'...
    '           tốn băng thông/bộ nhớ hơn.\n'...
    '  ─────────────────────────────────────────────────────────\n\n'...
    ]);
    input('  [Enter] để tiếp tục...\n', 's');
end

% =========================================================================
%  HELPERS DÙNG TRONG MENU
% =========================================================================

function [C, labels] = pick_topology(t)
    switch strtrim(t)
        case '1', C = scenario_chain();   labels = {'0','1','2'};
        case '2', C = scenario_diamond(); labels = {'0','1','2','3'};
        case '3', C = scenario_mesh5();   labels = {'0','1','2','3','4'};
        case '4', C = scenario_star();    labels = {'0','1','2','3','4'};
        case '5', C = scenario_6node();   labels = {'0','1','2','3','4','5'};
        otherwise, C = []; labels = {};
    end
end

function [use_sh, use_pr, mode_name] = pick_mode()
    fprintf('\n  Chọn chế độ chống Count-to-Infinity:\n');
    fprintf('  [1] Normal (không biện pháp)\n');
    fprintf('  [2] Split Horizon\n');
    fprintf('  [3] Poisoned Reverse\n\n');
    m = input('  → Nhập [1-3]: ', 's');
    switch strtrim(m)
        case '2', use_sh = true;  use_pr = false; mode_name = 'Split Horizon';
        case '3', use_sh = true;  use_pr = true;  mode_name = 'Poisoned Reverse';
        otherwise, use_sh = false; use_pr = false; mode_name = 'Normal';
    end
end
