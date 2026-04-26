function path = dvr_get_path(NH, src, dst)
% DVR_GET_PATH  Truy vết đường đi từ src đến dst theo bảng next-hop.
%
%   path = dvr_get_path(NH, src, dst)
%
%   Input:
%     NH   – bảng next-hop n×n (1-based index trong MATLAB)
%     src  – node nguồn (1-based)
%     dst  – node đích  (1-based)
%
%   Output:
%     path – mảng các node trên đường đi (1-based)
%             rỗng nếu không có đường (DV=Inf hoặc vòng lặp)
%
%   Lý do cần visited:
%     Sau link failure chưa hội tụ, bảng NH có thể chứa vòng lặp.
%     Dùng tập visited để dừng sớm tránh vòng vô hạn.

    if src == dst
        path = src;
        return;
    end

    path    = src;
    visited = false(1, size(NH,1));
    visited(src) = true;
    current = src;

    while current ~= dst
        nh = NH(current, dst);

        % Không có next-hop (link đứt hoặc chưa biết đường)
        if nh == 0
            path = [];
            return;
        end

        % Phát hiện vòng lặp
        if visited(nh)
            path = [];
            return;
        end

        path(end+1) = nh; %#ok<AGROW>
        visited(nh) = true;
        current = nh;
    end
end
