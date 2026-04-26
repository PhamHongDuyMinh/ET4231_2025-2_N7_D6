function dvr_print_paths(NH, C, labels)
% DVR_PRINT_PATHS  In tất cả đường đi ngắn nhất giữa mọi cặp node.
%
%   dvr_print_paths(NH, C, labels)

    n = size(NH, 1);

    % Tính DV từ C + NH hiện tại (chỉ dùng để lấy cost cuối)
    % Thực ra DV đã được truyền vào dvr_print_table, nhưng hàm này
    % tự tính lại từ NH để độc lập.
    fprintf('  ĐƯỜNG ĐI NGẮN NHẤT\n');
    fprintf('  %s\n', repmat('─', 1, 55));

    for src = 1:n
        for dst = 1:n
            if src == dst, continue; end

            path = dvr_get_path(NH, src, dst);

            if isempty(path)
                fprintf('  %s → %s : KHÔNG có đường đi\n', ...
                    labels{src}, labels{dst});
            else
                % Tính tổng chi phí
                total = 0;
                for k = 1:length(path)-1
                    total = total + C(path(k), path(k+1));
                end

                path_str = strjoin(labels(path), ' → ');
                fprintf('  %s → %s : cost=%-4g  [%s]\n', ...
                    labels{src}, labels{dst}, total, path_str);
            end
        end
    end
    fprintf('\n');
end
