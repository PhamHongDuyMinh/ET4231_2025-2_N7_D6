function [DV, NH, history, conv_iter] = dvr_run(C, use_sh, use_pr, ...
                                                  max_iter, NH_init)
% DVR_RUN  Chạy DVR cho đến khi hội tụ hoặc đạt max_iter.
%
%   [DV, NH, history, conv_iter] = dvr_run(C, use_sh, use_pr, max_iter)
%   [DV, NH, history, conv_iter] = dvr_run(C, use_sh, use_pr, max_iter, NH_init)
%
%   Input:
%     C        – ma trận chi phí n×n
%     use_sh   – bật Split Horizon
%     use_pr   – bật Poisoned Reverse
%     max_iter – số vòng lặp tối đa
%     NH_init  – (tùy chọn) bảng next-hop ban đầu, dùng khi tiếp tục
%                sau link failure (truyền NH từ lần chạy trước)
%
%   Output:
%     DV        – bảng DV cuối cùng (n×n)
%     NH        – bảng next-hop cuối cùng (n×n)
%     history   – mảng 3D (n × n × iter+1), snapshot DV qua từng iter
%     conv_iter – số iter đến khi hội tụ (0 nếu không hội tụ)
%
%   Lý do lưu history:
%     history dùng để vẽ đồ thị quá trình hội tụ và heatmap,
%     giúp quan sát rõ từng bước Bellman-Ford diễn ra như thế nào.

    n = size(C, 1);

    % Khởi tạo DV và NH
    [DV, NH] = dvr_init(C);

    % Nếu có NH từ lần chạy trước (sau link failure), dùng nó
    % nhưng reset DV theo C mới để tránh dùng route qua link đã chết
    if nargin == 5 && ~isempty(NH_init)
        NH = NH_init;
        % Reset DV: những route qua link bị xóa cần tính lại
        for i = 1:n
            for j = 1:n
                if i ~= j
                    nh = NH(i,j);
                    if nh > 0 && isinf(C(i, nh))
                        % Next-hop trực tiếp bị đứt → reset
                        DV(i,j) = Inf;
                        NH(i,j) = 0;
                    end
                end
            end
        end
    end

    % Snapshot iter 0 (trạng thái ban đầu)
    history = DV;          % n×n
    history = reshape(history, n, n, 1);

    conv_iter = 0;

    for k = 1:max_iter
        [DV, NH, changed] = dvr_update(C, DV, NH, use_sh, use_pr);

        % Lưu snapshot
        history = cat(3, history, DV);

        if ~changed
            conv_iter = k;
            break;
        end
    end
end
