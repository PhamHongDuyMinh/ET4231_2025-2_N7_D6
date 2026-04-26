% demo_auto.m  –  Chạy tự động tất cả kịch bản, không cần input.
% Dùng để kiểm tra nhanh và tạo figure xuất báo cáo.
%
% Chạy: >> demo_auto
%
% Kết quả: in ra Command Window + mở các figure MATLAB.
% Lưu ảnh: bỏ comment các dòng saveas() ở cuối mỗi section.

clc; clear; close all;
addpath(fileparts(mfilename('fullpath')));

fprintf('\n');
fprintf('══════════════════════════════════════════════════════════\n');
fprintf('  DEMO TỰ ĐỘNG – Distance Vector Routing\n');
fprintf('══════════════════════════════════════════════════════════\n\n');

% ══════════════════════════════════════════════════════════════
% DEMO 1: Hội tụ cơ bản – 5 topology
% ══════════════════════════════════════════════════════════════
fprintf('─── DEMO 1: HỘI TỤ CƠ BẢN ───\n\n');

topo_fns  = {@scenario_chain, @scenario_diamond, @scenario_mesh5, ...
             @scenario_star,  @scenario_6node};
topo_names = {'Chuỗi 3 node', 'Hình thoi 4 node', 'Partial mesh 5 node', ...
              'Hình sao 5 node', 'Mạng 6 node'};
label_sets = {
    {'0','1','2'},
    {'0','1','2','3'},
    {'0','1','2','3','4'},
    {'0','1','2','3','4'},
    {'0','1','2','3','4','5'}
};

for t = 1:numel(topo_fns)
    C      = topo_fns{t}();
    labels = label_sets{t};
    [DV, NH, history, conv_iter] = dvr_run(C, false, false, 50);

    if conv_iter > 0
        status = sprintf('hội tụ sau %d iter', conv_iter);
    else
        status = sprintf('KHÔNG hội tụ (%d iter)', size(history,3));
    end
    fprintf('  [%s]: %s\n', topo_names{t}, status);
    dvr_print_table(DV, NH, labels);
    dvr_print_paths(NH, C, labels);

    % Vẽ topology + convergence
    fig = figure('Name', topo_names{t}, 'NumberTitle','off');
    fig.Position(3:4) = [900, 380];
    subplot(1,2,1);
    dvr_visualize(C, labels, [], []);
    title(sprintf('Topology – %s', topo_names{t}));
    subplot(1,2,2);
    dvr_plot_convergence(history, labels, 'Quá trình hội tụ');

    % Uncomment để lưu ảnh:
    % saveas(fig, sprintf('output_%s_basic.png', topo_names{t}));
end

% ══════════════════════════════════════════════════════════════
% DEMO 2: Count-to-Infinity – so sánh 3 mode
% ══════════════════════════════════════════════════════════════
fprintf('\n─── DEMO 2: COUNT-TO-INFINITY – SO SÁNH 3 MODE ───\n');
fprintf('  Topology: 0─(1)─1─(1)─2  |  Link 1─2 đứt sau hội tụ\n\n');

modes     = {'Normal', 'Split Horizon', 'Poisoned Reverse'};
use_sh_v  = [false, true,  true ];
use_pr_v  = [false, false, true ];

fig_cti = figure('Name','Count-to-Infinity','NumberTitle','off');
fig_cti.Position = [100 100 1100 420];

C0     = scenario_chain();
labels = {'0','1','2'};
C_fail = C0;
C_fail(2,3) = Inf; C_fail(3,2) = Inf;

for m = 1:3
    % Phase 1: hội tụ ban đầu
    [~, NH1, ~, c1] = dvr_run(C0, use_sh_v(m), use_pr_v(m), 20);

    % Phase 2: tiếp tục từ state sau failure
    [~, ~, hist2, c2] = dvr_run(C_fail, use_sh_v(m), use_pr_v(m), 60, NH1);

    % Lịch sử cost(0→2): router 1 đến router 3
    costs = squeeze(hist2(1, 3, :));
    costs(isinf(costs)) = NaN;

    subplot(1,3,m);
    iters = 0:length(costs)-1;
    plot(iters, costs, 'b-o', 'LineWidth', 1.8, 'MarkerSize', 4);
    hold on;
    yl = [0, max([costs(~isnan(costs)); 5])];
    plot([0 0], yl * 1.1, 'r--', 'LineWidth', 1.5);
    text(0.2, yl(2)*1.0, 'Failure', 'Color','red','FontSize',8);
    hold off;

    xlabel('Iteration'); ylabel('cost(0→2)');
    title(modes{m}); grid on;

    if c2 > 0
        footer = sprintf('Hội tụ tại iter %d', length(costs)-1);
    else
        footer = 'KHÔNG hội tụ (CTI!)';
    end
    fprintf('  [%s] conv_1=%d | %s\n', modes{m}, c1, footer);
end

sgtitle('Count-to-Infinity – So sánh 3 mode', 'FontSize', 13);

% ══════════════════════════════════════════════════════════════
% DEMO 3: Link Failure trên mesh5 với Poisoned Reverse
% ══════════════════════════════════════════════════════════════
fprintf('\n─── DEMO 3: LINK FAILURE (mesh5, Poisoned Reverse) ───\n\n');

C5     = scenario_mesh5();
labels5 = {'0','1','2','3','4'};

% Phase 1
[DV5, NH5, hist5a, c5a] = dvr_run(C5, true, true, 30);
fprintf('  Phase 1 – Hội tụ sau %d iterations\n', c5a);
dvr_print_table(DV5, NH5, labels5);

% Link failure: xóa link 0─4 (index 1─5 trong MATLAB 1-based)
C5_fail = C5;
C5_fail(1,5) = Inf; C5_fail(5,1) = Inf;
fprintf('  ⚡ Link 0─4 bị đứt!\n\n');

% Phase 2
[DV5b, NH5b, hist5b, c5b] = dvr_run(C5_fail, true, true, 50, NH5);
if c5b > 0
    fprintf('  Phase 2 – Hội tụ lại sau %d iterations\n', c5b);
else
    fprintf('  Phase 2 – KHÔNG hội tụ!\n');
end
dvr_print_table(DV5b, NH5b, labels5);
dvr_print_paths(NH5b, C5_fail, labels5);

% Vẽ
fig3 = figure('Name','Link Failure mesh5','NumberTitle','off');
fig3.Position(3:4) = [1150, 450];

subplot(1,3,1);
dvr_visualize(C5, labels5, [], []);
title('Trước Failure');

subplot(1,3,2);
dvr_visualize(C5_fail, labels5, [1 5], []);
title('Sau Failure (link 0─4 đứt)');

subplot(1,3,3);
dvr_plot_dv_heatmap(hist5b, 1, labels5, 'DV Router 0 sau failure');

% ══════════════════════════════════════════════════════════════
% DEMO 4: Heatmap DV cho mạng hình thoi
% ══════════════════════════════════════════════════════════════
fprintf('\n─── DEMO 4: DV HEATMAP – Hình thoi 4 node ───\n\n');

C_d    = scenario_diamond();
labels_d = {'0','1','2','3'};
[~, ~, hist_d, c_d] = dvr_run(C_d, false, false, 20);
fprintf('  Hội tụ sau %d iterations\n', c_d);

fig4 = figure('Name','DV Heatmap – Diamond','NumberTitle','off');
fig4.Position(3:4) = [700, 400];
for r = 1:4
    subplot(2,2,r);
    dvr_plot_dv_heatmap(hist_d, r, labels_d, ...
        sprintf('DV Router %d', r-1));
end

fprintf('\n══════════════════════════════════════════════════════════\n');
fprintf('  Demo hoàn thành! Kiểm tra các cửa sổ Figure.\n');
fprintf('══════════════════════════════════════════════════════════\n\n');
