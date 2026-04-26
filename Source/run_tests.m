% run_tests.m  –  Chạy tất cả test cases, lưu kết quả vào Result/ và Images/
%
% Cách dùng: >> run_tests
%
% Script này tự động:
%   1. Tạo đủ thư mục Result/ và Images/ nếu chưa có
%   2. Chạy từng test scenario
%   3. Lưu mỗi test thành TestN.png (figure) + TestN.txt (bảng định tuyến)
%   4. Lưu Distribution_FF/FT/TF.fig vào Images/
%
% Quy ước tên file Distribution:
%   FF = (use_sh=false, use_pr=false)  –  Normal
%   TF = (use_sh=true,  use_pr=false)  –  Split Horizon
%   FT = (use_sh=true,  use_pr=true)   –  Poisoned Reverse

clc; clear; close all;

% ── Xác định đường dẫn gốc của repo ────────────────────────────────────
root = fileparts(fileparts(mfilename('fullpath')));   % lên trên Source/
result_root = fullfile(root, 'Result');
images_root = fullfile(root, 'Images');

% ── Tạo thư mục nếu chưa có ────────────────────────────────────────────
dirs_needed = {
    fullfile(result_root, 'CountToInfinity_WithDVupdate', 'Test1'),
    fullfile(result_root, 'CountToInfinity_WithDVupdate', 'Test2'),
    fullfile(result_root, 'CountToInfinity_WithDVupdate', 'Test3'),
    fullfile(result_root, 'LessOneLinkFailure',  'Test1'),
    fullfile(result_root, 'LessOneLinkFailure',  'Test2'),
    fullfile(result_root, 'MultipleLinkFailure', 'Test1'),
    fullfile(result_root, 'MultipleLinkFailure', 'Test2'),
    fullfile(result_root, 'PoisonedReverse',     'Test1'),
    fullfile(result_root, 'PoisonedReverse',     'Test2'),
    fullfile(result_root, 'SplitHorizon',        'Test1'),
    fullfile(result_root, 'SplitHorizon',        'Test2'),
    images_root,
};
for k = 1:numel(dirs_needed)
    if ~exist(dirs_needed{k}, 'dir'), mkdir(dirs_needed{k}); end
end

fprintf('\n══════════════════════════════════════════════════════════\n');
fprintf('  DVR Test Runner  –  ET4231 2025-2 Đề số 6\n');
fprintf('══════════════════════════════════════════════════════════\n\n');

% ══════════════════════════════════════════════════════════════
% 1. CountToInfinity_WithDVupdate
%    Test1 = Normal  |  Test2 = Split Horizon  |  Test3 = Poisoned Reverse
% ══════════════════════════════════════════════════════════════
fprintf('─── [1/5] CountToInfinity_WithDVupdate ───\n\n');

cti_dir   = fullfile(result_root, 'CountToInfinity_WithDVupdate');
C_chain   = scenario_chain();
labels_3  = {'0','1','2'};
C_fail    = C_chain; C_fail(2,3)=Inf; C_fail(3,2)=Inf;

modes     = {'Normal','Split Horizon','Poisoned Reverse'};
use_sh_v  = [false, true,  true ];
use_pr_v  = [false, false, true ];

for m = 1:3
    test_dir = fullfile(cti_dir, sprintf('Test%d', m));

    % Phase 1: hội tụ
    [~, NH1, ~, c1] = dvr_run(C_chain, use_sh_v(m), use_pr_v(m), 20);
    % Phase 2: sau failure
    [DV2, NH2, hist2, c2] = dvr_run(C_fail, use_sh_v(m), use_pr_v(m), 80, NH1);

    % ── Vẽ figure ──
    fig = figure('Visible','off');
    fig.Position(3:4) = [1000, 380];

    subplot(1,3,1);
    dvr_visualize(C_chain, labels_3, [2 3], []);
    title(sprintf('Topology sau failure [%s]', modes{m}));

    subplot(1,3,2);
    costs = squeeze(hist2(1,3,:));
    costs(isinf(costs)) = NaN;
    plot(0:numel(costs)-1, costs, 'b-o','LineWidth',1.8,'MarkerSize',4);
    hold on;
    yl = ylim; plot([0 0],[0 yl(2)*1.2],'r--','LineWidth',1.5);
    text(0.2,yl(2)*0.9,'Link Failure','Color','red','FontSize',8);
    hold off;
    xlabel('Iteration'); ylabel('cost(0\rightarrow2)');
    title(sprintf('cost(0→2) – %s', modes{m})); grid on;

    subplot(1,3,3);
    dvr_plot_convergence(hist2, labels_3, 'DV Convergence');

    sgtitle(sprintf('Count-to-Infinity – %s', modes{m}),'FontSize',12);

    % Lưu PNG
    png_path = fullfile(test_dir, sprintf('Test%d.png', m));
    exportgraphics(fig, png_path, 'Resolution', 150);
    close(fig);

    % ── Ghi TXT ──
    txt_path = fullfile(test_dir, sprintf('Test%d.txt', m));
    fid = fopen(txt_path, 'w');
    fprintf(fid, 'Test%d - Count-to-Infinity - Mode: %s\n', m, modes{m});
    fprintf(fid, '================================================\n\n');
    fprintf(fid, 'Topology: 0─(1)─1─(1)─2\n');
    fprintf(fid, 'Link bi dut: 1─2\n\n');
    fprintf(fid, 'Phase 1 (truoc failure):\n');
    fprintf(fid, '  Hoi tu sau: %d iteration(s)\n\n', c1);
    fprintf(fid, 'Phase 2 (sau failure):\n');
    if c2 > 0
        fprintf(fid, '  Hoi tu lai sau: %d iteration(s)\n', c2);
        fprintf(fid, '  cost(0->2) cuoi = %g\n\n', DV2(1,3));
    else
        fprintf(fid, '  KHONG hoi tu (Count-to-Infinity!)\n');
        fprintf(fid, '  cost(0->2) cuoi = %g\n\n', DV2(1,3));
    end
    fprintf(fid, 'Bang dinh tuyen cuoi (sau failure):\n');
    fprintf(fid, '  Router | Dest | Cost | NextHop\n');
    fprintf(fid, '  ------   ----   ----   -------\n');
    for i = 1:3
        for j = 1:3
            if i==j, continue; end
            c = DV2(i,j);
            nh = NH2(i,j);
            cs = '  INF'; if ~isinf(c), cs = sprintf('%5g',c); end
            ns = '-'; if nh>0, ns = labels_3{nh}; end
            fprintf(fid, '  %6s   %4s   %s   %7s\n', ...
                labels_3{i}, labels_3{j}, cs, ns);
        end
    end
    fclose(fid);

    status = 'khong hoi tu'; if c2>0, status=sprintf('hoi tu iter %d',c2); end
    fprintf('  Test%d [%s]: %s → %s\n', m, modes{m}, ...
        sprintf('conv_1=%d',c1), status);
end

% Docs.txt cho CountToInfinity
fid = fopen(fullfile(cti_dir,'Docs.txt'),'w');
fprintf(fid, 'CountToInfinity_WithDVupdate – Mo ta kich ban\n');
fprintf(fid, '================================================\n\n');
fprintf(fid, 'Topology: chui thang 0-(1)-1-(1)-2\n');
fprintf(fid, 'Kich ban: sau khi mang hoi tu, link 1-2 bi dut.\n');
fprintf(fid, 'Quan sat hien tuong Count-to-Infinity o 3 mode:\n\n');
fprintf(fid, '  Test1: Normal          – CTI xay ra, cost tang den INF\n');
fprintf(fid, '  Test2: Split Horizon   – Giam CTI, hoi tu nhanh hon\n');
fprintf(fid, '  Test3: Poisoned Reverse– Hoi tu nhanh nhat, loai bo vong 2 node\n\n');
fprintf(fid, 'Cong thuc Bellman-Ford:\n');
fprintf(fid, '  D_x(y) = min_v { cost(x,v) + D_v(y) }\n');
fclose(fid);

% ══════════════════════════════════════════════════════════════
% 2. LessOneLinkFailure  (1 link dut, mesh5 va diamond)
% ══════════════════════════════════════════════════════════════
fprintf('\n─── [2/5] LessOneLinkFailure ───\n\n');

less_dir = fullfile(result_root, 'LessOneLinkFailure');

% Test1: diamond, link 0-1 dut, Normal mode
C_d = scenario_diamond(); labels_4 = {'0','1','2','3'};
[~,NH_d,~,cd1] = dvr_run(C_d, false, false, 30);
C_d2 = C_d; C_d2(1,2)=Inf; C_d2(2,1)=Inf;
[DV_d2, NH_d2, hist_d2, cd2] = dvr_run(C_d2, false, false, 50, NH_d);
save_test_result(fullfile(less_dir,'Test1'), 1, ...
    C_d, C_d2, [1 2], labels_4, DV_d2, NH_d2, hist_d2, cd1, cd2, ...
    'LessOneLinkFailure','diamond 4-node, link 0-1 dut, Normal');

% Test2: mesh5, link 0-4 dut, Split Horizon
C_m = scenario_mesh5(); labels_5 = {'0','1','2','3','4'};
[~,NH_m,~,cm1] = dvr_run(C_m, true, false, 30);
C_m2 = C_m; C_m2(1,5)=Inf; C_m2(5,1)=Inf;
[DV_m2, NH_m2, hist_m2, cm2] = dvr_run(C_m2, true, false, 50, NH_m);
save_test_result(fullfile(less_dir,'Test2'), 2, ...
    C_m, C_m2, [1 5], labels_5, DV_m2, NH_m2, hist_m2, cm1, cm2, ...
    'LessOneLinkFailure','mesh5, link 0-4 dut, Split Horizon');

% Docs.txt
fid = fopen(fullfile(less_dir,'Docs.txt'),'w');
fprintf(fid,'LessOneLinkFailure – Mo ta kich ban\n');
fprintf(fid,'=====================================\n\n');
fprintf(fid,'Kich ban: xoa dung 1 link sau khi mang da hoi tu.\n');
fprintf(fid,'Quan sat: mang tim lai duong di thay the.\n\n');
fprintf(fid,'  Test1: diamond 4-node, link 0-1 dut, mode Normal\n');
fprintf(fid,'  Test2: mesh5,  link 0-4 dut, mode Split Horizon\n');
fclose(fid);

% ══════════════════════════════════════════════════════════════
% 3. MultipleLinkFailure  (2+ link dut)
% ══════════════════════════════════════════════════════════════
fprintf('\n─── [3/5] MultipleLinkFailure ───\n\n');

multi_dir = fullfile(result_root, 'MultipleLinkFailure');

% Test1: mesh5, dut 2 link (0-1 va 2-4), Poisoned Reverse
C_m = scenario_mesh5();
[~,NH_m,~,cm1] = dvr_run(C_m, true, true, 30);
C_mf = C_m;
C_mf(1,2)=Inf; C_mf(2,1)=Inf;
C_mf(3,5)=Inf; C_mf(5,3)=Inf;
[DV_mf,NH_mf,hist_mf,cm2] = dvr_run(C_mf, true, true, 60, NH_m);
save_test_result(fullfile(multi_dir,'Test1'), 1, ...
    C_m, C_mf, [], labels_5, DV_mf, NH_mf, hist_mf, cm1, cm2, ...
    'MultipleLinkFailure','mesh5, dut link 0-1 va 2-4, Poisoned Reverse');

% Test2: 6-node, dut 2 link (0-1 va 4-5)
C_6 = scenario_6node(); labels_6 = {'0','1','2','3','4','5'};
[~,NH_6,~,c61] = dvr_run(C_6, true, true, 30);
C_6f = C_6;
C_6f(1,2)=Inf; C_6f(2,1)=Inf;
C_6f(5,6)=Inf; C_6f(6,5)=Inf;
[DV_6f,NH_6f,hist_6f,c62] = dvr_run(C_6f, true, true, 60, NH_6);
save_test_result(fullfile(multi_dir,'Test2'), 2, ...
    C_6, C_6f, [], labels_6, DV_6f, NH_6f, hist_6f, c61, c62, ...
    'MultipleLinkFailure','6-node, dut link 0-1 va 4-5, Poisoned Reverse');

fid = fopen(fullfile(multi_dir,'Docs.txt'),'w');
fprintf(fid,'MultipleLinkFailure – Mo ta kich ban\n');
fprintf(fid,'======================================\n\n');
fprintf(fid,'Kich ban: xoa dong thoi 2 link sau khi mang hoi tu.\n');
fprintf(fid,'Quan sat kha nang phuc hoi va rui ro phan manh mang.\n\n');
fprintf(fid,'  Test1: mesh5,  dut link 0-1 va 2-4, mode Poisoned Reverse\n');
fprintf(fid,'  Test2: 6-node, dut link 0-1 va 4-5, mode Poisoned Reverse\n');
fclose(fid);

% ══════════════════════════════════════════════════════════════
% 4. SplitHorizon  –  so sanh Normal vs SH
% ══════════════════════════════════════════════════════════════
fprintf('\n─── [4/5] SplitHorizon ───\n\n');

sh_dir = fullfile(result_root, 'SplitHorizon');

% Test1: chain, link dut, Normal vs SH side-by-side
C_ch = scenario_chain();
fig = figure('Visible','off'); fig.Position(3:4) = [900,360];
C_chf = C_ch; C_chf(2,3)=Inf; C_chf(3,2)=Inf;
for m_idx = 1:2
    use_sh_t = (m_idx == 2);
    [~,NH_t,~,c1t] = dvr_run(C_ch,use_sh_t,false,20);
    [DV_t,~,hist_t,c2t] = dvr_run(C_chf,use_sh_t,false,60,NH_t);
    costs = squeeze(hist_t(1,3,:)); costs(isinf(costs)) = NaN;
    subplot(1,2,m_idx);
    plot(0:numel(costs)-1,costs,'b-o','LineWidth',1.8,'MarkerSize',4);
    hold on;
    yl = ylim; plot([0 0],[0 yl(2)*1.2],'r--','LineWidth',1.5);
    text(0.2,yl(2)*0.9,'Failure','Color','red','FontSize',8);
    hold off;
    lbl = 'Normal'; if use_sh_t, lbl='Split Horizon'; end
    xlabel('Iteration'); ylabel('cost(0→2)'); title(lbl); grid on;
end
sgtitle('Normal vs Split Horizon – chain topology','FontSize',12);
png1 = fullfile(sh_dir,'Test1','Test1.png');
exportgraphics(fig, png1, 'Resolution',150); close(fig);
write_docs_txt(fullfile(sh_dir,'Test1','Test1.txt'), ...
    'SplitHorizon Test1','chain topology','link 1-2 dut', ...
    'So sanh Normal vs Split Horizon – quan sat toc do hoi tu');

% Test2: diamond, link dut, SH mode day du
C_dia = scenario_diamond();
[~,NH_dia,~,cdia1] = dvr_run(C_dia,true,false,30);
C_diaf = C_dia; C_diaf(1,2)=Inf; C_diaf(2,1)=Inf;
[DV_diaf,NH_diaf,hist_diaf,cdia2] = dvr_run(C_diaf,true,false,50,NH_dia);
save_test_result(fullfile(sh_dir,'Test2'), 2, ...
    C_dia, C_diaf, [1 2], labels_4, DV_diaf, NH_diaf, hist_diaf, cdia1, cdia2, ...
    'SplitHorizon','diamond 4-node, link 0-1 dut, Split Horizon');

fid = fopen(fullfile(sh_dir,'Docs.txt'),'w');
fprintf(fid,'SplitHorizon – Mo ta kich ban\n');
fprintf(fid,'================================\n\n');
fprintf(fid,'Co che: router khong quang ba route nguoc lai neighbor\n');
fprintf(fid,'da cung cap route do (tranh routing loop 2-node).\n\n');
fprintf(fid,'  Test1: chain, so sanh Normal vs Split Horizon\n');
fprintf(fid,'  Test2: diamond 4-node, link 0-1 dut, Split Horizon day du\n');
fclose(fid);

% ══════════════════════════════════════════════════════════════
% 5. PoisonedReverse
% ══════════════════════════════════════════════════════════════
fprintf('\n─── [5/5] PoisonedReverse ───\n\n');

pr_dir = fullfile(result_root, 'PoisonedReverse');

% Test1: chain, so sanh SH vs PR
fig = figure('Visible','off'); fig.Position(3:4) = [900,360];
C_chf2 = C_ch; C_chf2(2,3)=Inf; C_chf2(3,2)=Inf;
modes_pr = {'Split Horizon','Poisoned Reverse'};
sh_pr    = [true true]; pr_pr = [false true];
for m_idx = 1:2
    [~,NH_pr,~,c1pr] = dvr_run(C_ch,sh_pr(m_idx),pr_pr(m_idx),20);
    [~,~,hist_pr,~]  = dvr_run(C_chf2,sh_pr(m_idx),pr_pr(m_idx),40,NH_pr);
    costs = squeeze(hist_pr(1,3,:)); costs(isinf(costs))=NaN;
    subplot(1,2,m_idx);
    plot(0:numel(costs)-1,costs,'b-o','LineWidth',1.8,'MarkerSize',4);
    hold on;
    yl = ylim; plot([0 0],[0 max([yl(2)*1.2,5])],'r--','LineWidth',1.5);
    text(0.2,max([yl(2)*0.9,4]),'Failure','Color','red','FontSize',8);
    hold off;
    xlabel('Iteration'); ylabel('cost(0→2)');
    title(modes_pr{m_idx}); grid on;
end
sgtitle('Split Horizon vs Poisoned Reverse','FontSize',12);
exportgraphics(fig, fullfile(pr_dir,'Test1','Test1.png'),'Resolution',150);
close(fig);
write_docs_txt(fullfile(pr_dir,'Test1','Test1.txt'), ...
    'PoisonedReverse Test1','chain topology','link 1-2 dut', ...
    'So sanh Split Horizon vs Poisoned Reverse');

% Test2: mesh5 + PR
C_m = scenario_mesh5();
[~,NH_m2,~,cpm1] = dvr_run(C_m,true,true,30);
C_mpr = C_m; C_mpr(1,2)=Inf; C_mpr(2,1)=Inf;
[DV_mpr,NH_mpr,hist_mpr,cpm2] = dvr_run(C_mpr,true,true,50,NH_m2);
save_test_result(fullfile(pr_dir,'Test2'), 2, ...
    C_m, C_mpr, [1 2], labels_5, DV_mpr, NH_mpr, hist_mpr, cpm1, cpm2, ...
    'PoisonedReverse','mesh5, link 0-1 dut, Poisoned Reverse');

fid = fopen(fullfile(pr_dir,'Docs.txt'),'w');
fprintf(fid,'PoisonedReverse – Mo ta kich ban\n');
fprintf(fid,'==================================\n\n');
fprintf(fid,'Co che: quang ba route voi cost=INF nguoc lai neighbor\n');
fprintf(fid,'da cung cap route do. Manh hon Split Horizon.\n\n');
fprintf(fid,'  Test1: chain, so sanh SH vs PR tren cung topology\n');
fprintf(fid,'  Test2: mesh5, link 0-1 dut, Poisoned Reverse day du\n');
fclose(fid);

% ══════════════════════════════════════════════════════════════
% 6. Luu Images/  (Distribution_FF, TF, FT .fig)
% ══════════════════════════════════════════════════════════════
fprintf('\n─── [6/6] Saving Images/ (.fig files) ───\n\n');

img_configs = {
    'FF', false, false, 'Normal (no SH, no PR)';
    'TF', true,  false, 'Split Horizon';
    'FT', true,  true,  'Poisoned Reverse';
};

C_base = scenario_mesh5();
for k = 1:3
    suffix  = img_configs{k,1};
    ush     = img_configs{k,2};
    upr     = img_configs{k,3};
    lbl_str = img_configs{k,4};

    [~, ~, hist_img, ~] = dvr_run(C_base, ush, upr, 40);

    fig = figure('Visible','off','Name', ...
        sprintf('Distribution_%s – %s', suffix, lbl_str));
    fig.Position(3:4) = [900, 380];

    subplot(1,2,1);
    dvr_visualize(C_base, labels_5, [], []);
    title(sprintf('Topology – mesh5 [%s]', lbl_str));

    subplot(1,2,2);
    dvr_plot_convergence(hist_img, labels_5, ...
        sprintf('Convergence [%s]', lbl_str));

    % Luu .fig (giu nguyen figure object de mo lai trong MATLAB)
    fig_path = fullfile(images_root, sprintf('Distribution_%s.fig', suffix));
    savefig(fig, fig_path);
    close(fig);
    fprintf('  Saved Distribution_%s.fig\n', suffix);
end

% ══════════════════════════════════════════════════════════════
% TONG KET
% ══════════════════════════════════════════════════════════════
fprintf('\n══════════════════════════════════════════════════════════\n');
fprintf('  Hoan thanh! Ket qua da luu vao:\n');
fprintf('    %s\\\n', result_root);
fprintf('    %s\\\n', images_root);
fprintf('══════════════════════════════════════════════════════════\n\n');

% =========================================================================
%  HELPER FUNCTIONS
% =========================================================================

function save_test_result(test_dir, test_num, C_before, C_after, ...
    failed_link, labels, DV, NH, history, c1, c2, scenario_name, desc)
% Luu TestN.png + TestN.txt vao thu muc test_dir

    n = size(C_before, 1);

    % ── Figure ──
    fig = figure('Visible','off');
    fig.Position(3:4) = [1050, 380];

    subplot(1,3,1);
    dvr_visualize(C_before, labels, [], []);
    title('Truoc failure');

    subplot(1,3,2);
    dvr_visualize(C_after, labels, failed_link, []);
    title('Sau failure');

    subplot(1,3,3);
    dvr_plot_convergence(history, labels, 'Convergence sau failure');

    sgtitle(sprintf('%s – Test%d', scenario_name, test_num), 'FontSize',11);

    png_path = fullfile(test_dir, sprintf('Test%d.png', test_num));
    exportgraphics(fig, png_path, 'Resolution', 150);
    close(fig);

    % ── TXT ──
    txt_path = fullfile(test_dir, sprintf('Test%d.txt', test_num));
    fid = fopen(txt_path, 'w');
    fprintf(fid, 'Test%d – %s\n', test_num, scenario_name);
    fprintf(fid, '%s\n\n', repmat('=', 1, 50));
    fprintf(fid, 'Mo ta: %s\n\n', desc);
    fprintf(fid, 'Phase 1 (truoc failure): hoi tu sau %d iter\n', c1);
    if c2 > 0
        fprintf(fid, 'Phase 2 (sau failure) : hoi tu lai sau %d iter\n\n', c2);
    else
        fprintf(fid, 'Phase 2 (sau failure) : KHONG hoi tu!\n\n');
    end
    fprintf(fid, 'Bang dinh tuyen cuoi:\n');
    fprintf(fid, '  %-8s %-8s %-8s %-8s\n','Router','Dest','Cost','NextHop');
    fprintf(fid, '  %s\n', repmat('-',1,34));
    for i = 1:n
        for j = 1:n
            if i==j, continue; end
            c = DV(i,j); nh = NH(i,j);
            cs = 'INF'; if ~isinf(c), cs = num2str(c); end
            ns = '-';   if nh>0, ns = labels{nh}; end
            fprintf(fid,'  %-8s %-8s %-8s %-8s\n', ...
                labels{i}, labels{j}, cs, ns);
        end
    end
    fclose(fid);

    status = 'khong hoi tu';
    if c2 > 0, status = sprintf('hoi tu sau %d iter', c2); end
    fprintf('  Test%d [%s]: %s\n', test_num, scenario_name, status);
end

function write_docs_txt(path, title_str, topo_str, event_str, note_str)
    fid = fopen(path, 'w');
    fprintf(fid, '%s\n', title_str);
    fprintf(fid, '%s\n\n', repmat('=',1,length(title_str)));
    fprintf(fid, 'Topology : %s\n', topo_str);
    fprintf(fid, 'Su kien  : %s\n', event_str);
    fprintf(fid, 'Ghi chu  : %s\n', note_str);
    fclose(fid);
end
