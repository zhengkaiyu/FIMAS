function [ status, message ] = display_metainfo( obj, data_idx, to_sort, output_to )
% display_metainfo display in file information in tables or text field
%   specify which data data_format and the file index
% Usage: display_metainfo( data_index, to_sort, output_handle )
%   output_handle can be table,edit box or command line

%% function complete

status = false;
message='empty';

try
    % avoide template which has no file info
    if isempty(obj.data(data_idx).metainfo)
        info = [];
    else
        % Recursively accumulate metadata info into a cell array with two columns
        info = exhaust_display_fields(obj.data(data_idx).metainfo, 'root');

        % Convert all values to string format
        info = cellfun(@(x) convert_to_str(x), info, 'UniformOutput', false);

        if to_sort
            % Sort based on the first column (field names)
            [~, f_order] = sort(info(:,1));
            info = info(f_order, :);
        end
    end

    % Output handling
    if isempty(output_to)
        % Return formatted HTML strings as message
        message = cellfun(@(x) sprintf(['<html><table border=0 width=400 ', ...
            'color=#C0C0C0 bgcolor=#000000><tr><td>%s</td></tr></table></html>'], x(:)'), ...
            info, 'UniformOutput', false);
    elseif ishandle(output_to)
        % Set the data to a GUI table if output_to is a valid handle
        set(output_to, 'Data', info);
    else
        % Otherwise, output to the command line
        for i = 1:size(info,1)
            fprintf('%s: %s\n', info{i,1}, info{i,2});
        end
    end

    status = true;
catch exception
    message = sprintf('%s\n', exception.message);
end
end