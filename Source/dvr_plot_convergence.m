function dvr_plot_convergence(history, labels, fig_title)
% DVR_PLOT_CONVERGENCE  Vẽ đồ thị cost thay đổi qua từng iteration.
%
%   dvr_plot_convergence(history, labels, fig_title)
%
%   Input:
%     history   – mảng 3D n×n×(iter+1), snapshot DV qua các iteration
%     labels    – cell array tên node
%     fig_title – tiêu đề đồ thị
%
%   Mỗi đường = cost(src → dst) theo iteration.
%   Cost = Inf được thay bằng NaN để matplotlib không vẽ điểm đó.
%   Giúp quan sát rõ: tốc độ hội tụ, giá trị ổn định, hiện tượng CTI.

    n     = size(history, 1);
    iters = size(history, 3);

    % Dùng colormap để phân biệt các đường
    cmap = lines(n * n);
    color_idx = 0;

    hold on;

    for src = 1:n
        for dst = 1:n
            if src == dst, continue; end

            color_idx = color_idx + 1;

            % Lấy cost qua các iteration
            costs = squeeze(history(src, dst, :));

            % Thay Inf bằng NaN (MATLAB plot bỏ qua NaN)
            costs(isinf(costs)) = NaN;

            % Chỉ vẽ nếu không phải toàn NaN
            if all(isnan(costs)), continue; end

            plot(0:iters-1, costs, ...
                'Color',   cmap(color_idx, :), ...
                'LineWidth', 1.4, ...
                'Marker',  'o', ...
                'MarkerSize', 3, ...
                'DisplayName', sprintf('%s→%s', labels{src}, labels{dst}));
        end
    end

    hold off;

    xlabel('Iteration');
    ylabel('Chi phí (cost)');
    title(fig_title, 'FontSize', 11);
    grid on;
    box on;
    set(gca, 'XMinorGrid', 'on');

    % Chỉ thêm legend khi ít đường (n ≤ 4)
    if n <= 4
        legend('Location', 'best', 'FontSize', 7);
    end

    xlim([-0.5, iters-0.5]);
    xticks(0:iters-1);
end
