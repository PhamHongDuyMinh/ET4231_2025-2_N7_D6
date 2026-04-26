function dvr_plot_dv_heatmap(history, router_idx, labels, fig_title)
% DVR_PLOT_DV_HEATMAP  Vẽ heatmap Distance Vector của một router qua các iteration.
%
%   dvr_plot_dv_heatmap(history, router_idx, labels, fig_title)
%
%   Rows = các iteration, Cols = destination node
%   Màu xanh = cost thấp, đỏ = INF
%
%   Input:
%     history    – mảng 3D n×n×(iter+1)
%     router_idx – index router cần xem (1-based)
%     labels     – cell array tên node
%     fig_title  – tiêu đề

    n         = size(history, 1);
    num_iters = size(history, 3);

    % Tích lũy matrix: rows=iters, cols=dest
    M = zeros(num_iters, n);
    for k = 1:num_iters
        M(k, :) = history(router_idx, :, k);
    end

    % Tìm max hữu hạn để scale màu
    finite_vals = M(~isinf(M));
    if isempty(finite_vals)
        max_val = 1;
    else
        max_val = max(finite_vals);
    end

    % Thay Inf bằng max_val * 1.3 (để hiển thị màu đỏ riêng)
    INF_DISPLAY = max_val * 1.3 + 1;
    M_display   = M;
    M_display(isinf(M)) = INF_DISPLAY;

    imagesc(M_display);
    colormap(flipud(hot));    % đỏ = lớn/INF, vàng-trắng = nhỏ

    % Cập nhật colorbar
    cb = colorbar;
    cb.Label.String = 'Cost (đỏ = INF)';

    % Ghi nhãn số lên ô
    for r = 1:num_iters
        for c = 1:n
            val = M(r, c);
            if isinf(val)
                str = '∞';
                txt_color = [1 1 1];
            else
                str = num2str(val);
                txt_color = [0 0 0];
            end
            text(c, r, str, ...
                'HorizontalAlignment', 'center', ...
                'VerticalAlignment',   'middle', ...
                'FontSize', 8, ...
                'Color', txt_color);
        end
    end

    % Nhãn trục
    set(gca, ...
        'XTick',      1:n, ...
        'XTickLabel', labels, ...
        'YTick',      1:num_iters, ...
        'YTickLabel', arrayfun(@(x) sprintf('Iter %d', x-1), ...
                               1:num_iters, 'UniformOutput', false));

    xlabel('Destination Node');
    ylabel('Iteration');
    if nargin >= 4 && ~isempty(fig_title)
        title(fig_title, 'FontSize', 11);
    else
        title(sprintf('Distance Vector – Router %s', labels{router_idx}));
    end
end
