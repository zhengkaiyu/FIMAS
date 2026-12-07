function [ status, message ] = display_datainfo( obj, data_idx, output_to )
%DISP_DATAINFO display file indata_formation in tables or text field
%   specify which data data_format and the file index

%% function complete

status = false;
message='empty';

try
    % Initialize content with base fields.
    content = { 'dataname', obj.data(data_idx).dataname;
                'datatype', obj.data(data_idx).datatype };

    % If datainfo exists, extract it recursively using exhaust_disp.
    if isfield(obj.data(data_idx), 'datainfo')
        % 'datainfo' is the base label for recursive extraction.
        dataInfoContent = exhaust_display_fields(obj.data(data_idx).datainfo, '');
        % Append the recursive output.
        content = [content; dataInfoContent];
    end

    % Convert every value to a string using convert_to_str.
    content(:,2) = cellfun(@convert_to_str, content(:,2), 'UniformOutput', false);

    % Output handling:
    if isempty(output_to)
        % Print each entry to the command window.
        for i = 1:size(content, 1)
            fprintf('%s: %s\n', content{i,1}, content{i,2});
        end
        message = content;
    elseif ishandle(output_to)
        % Assume output_to is a valid handle (e.g., a uitable)
        set(output_to, 'Data', content);
        message = content;
    else
         % Otherwise, output to the command line
        for i = 1:size(content,1)
            fprintf('%s: %s\n', content{i,1}, content{i,2});
        end
    end

    status = true;

catch exception
    message = sprintf('%s\n', exception.message);
end
end