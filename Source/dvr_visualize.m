function dvr_visualize(C, labels, failed_link, highlight_path)
% DVR_VISUALIZE  Vẽ topology mạng sử dụng MATLAB graph object.
%
%   dvr_visualize(C, labels, failed_link, highlight_path)
%
%   Input:
%     C             – ma trận chi phí n×n
%     labels        – cell array tên node
%     failed_link   – [a b] 1-based index của link vừa đứt ([] nếu không có)
%     highlight_path– mảng node IDs cần highlight đường đi ([] nếu không)
%
%   Lý do dùng graph():
%     MATLAB R2015b+ có sẵn graph/digraph + plot() với giao diện đẹp,
%     không cần Toolbox bổ sung. Hàm này tương thích MATLAB R2016b+.

    n = size(C, 1);

    % ── Xây dựng danh sách cạnh ──────────────────────────────────────────
    src_nodes = [];
    dst_nodes = [];
    weights   = [];

    for i = 1:n
        for j = i+1:n
            if C(i,j) < Inf
                src_nodes(end+1) = i; %#ok
                dst_nodes(end+1) = j; %#ok
                weights(end+1)   = C(i,j); %#ok
            end
        end
    end

    if isempty(src_nodes)
        text(0.5, 0.5, 'Không có link', 'HorizontalAlignment','center');
        return;
    end

    G = graph(src_nodes, dst_nodes, weights, labels);

    % ── Xác định màu cạnh ────────────────────────────────────────────────
    num_edges = numedges(G);
    edge_colors = repmat([0.4 0.4 0.4], num_edges, 1);  % xám mặc định
    edge_widths = ones(1, num_edges) * 1.5;

    % Highlight đường đi ngắn nhất
    if ~isempty(highlight_path) && length(highlight_path) > 1
        for k = 1:length(highlight_path)-1
            eid = findedge(G, highlight_path(k), highlight_path(k+1));
            if eid > 0
                edge_colors(eid,:) = [0.18 0.80 0.44];   % xanh lá
                edge_widths(eid)   = 3.5;
            end
        end
    end

    % Đánh dấu link bị đứt (vẽ nét đứt đỏ – workaround: dùng màu đỏ)
    % MATLAB graph không hỗ trợ nét đứt per-edge, nên dùng màu đỏ đậm
    failed_eid = [];
    if ~isempty(failed_link) && length(failed_link) == 2
        % Link đứt không còn trong G nên ta vẽ riêng bên dưới
        failed_eid = failed_link;
    end

    % ── Vẽ graph ─────────────────────────────────────────────────────────
    h = plot(G, ...
        'Layout',       'force', ...
        'EdgeColor',    edge_colors, ...
        'LineWidth',    edge_widths, ...
        'NodeColor',    [0.20 0.60 0.86], ...
        'MarkerSize',   12, ...
        'NodeFontSize', 11, ...
        'EdgeFontSize', 9);

    % Hiển thị nhãn trọng số cạnh
    labeledge(h, src_nodes, dst_nodes, weights);

    % ── Vẽ link đứt bằng annotation ─────────────────────────────────────
    if ~isempty(failed_eid)
        % Lấy tọa độ 2 node
        a = failed_eid(1); b = failed_eid(2);
        xa = h.XData(a); ya = h.YData(a);
        xb = h.XData(b); yb = h.YData(b);

        hold on;
        plot([xa xb], [ya yb], 'r--', 'LineWidth', 2.5);
        text((xa+xb)/2, (ya+yb)/2, '✗ FAIL', ...
            'Color','red', 'FontSize',9, 'HorizontalAlignment','center');
        hold off;
    end

    % ── Tô màu node theo trạng thái ─────────────────────────────────────
    if ~isempty(failed_eid)
        % Node liên quan đến link đứt: màu cam
        highlight(h, failed_eid, 'NodeColor', [0.93 0.46 0.14], ...
                  'MarkerSize', 13);
    end

    axis off;
    set(gca, 'Color', [0.97 0.97 0.97]);
end
