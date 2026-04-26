function dvr_print_table(DV, NH, labels)
% DVR_PRINT_TABLE  In bảng định tuyến đẹp ra Command Window.
%
%   dvr_print_table(DV, NH, labels)
%
%   Input:
%     DV     – bảng DV n×n
%     NH     – bảng next-hop n×n
%     labels – cell array tên node {'0','1',...}

    n = size(DV, 1);
    col_w = 8;  % độ rộng mỗi cột

    fprintf('\n  BẢNG ĐỊNH TUYẾN\n');
    fprintf('  %s\n', repmat('─', 1, 6 + n*(col_w+3)));

    for i = 1:n
        fprintf('\n  Router %s:\n', labels{i});
        fprintf('  %-8s %-8s %-8s\n', 'Đích', 'Chi phí', 'Next Hop');
        fprintf('  %s\n', repmat('─', 1, 26));

        for j = 1:n
            if j == i
                cost_str = '0';
                nh_str   = labels{i};
            elseif isinf(DV(i,j))
                cost_str = 'INF';
                nh_str   = '—';
            else
                cost_str = num2str(DV(i,j));
                nh_idx   = NH(i,j);
                if nh_idx > 0
                    nh_str = labels{nh_idx};
                else
                    nh_str = '—';
                end
            end
            fprintf('  %-8s %-8s %-8s\n', labels{j}, cost_str, nh_str);
        end
    end
    fprintf('\n');
end
