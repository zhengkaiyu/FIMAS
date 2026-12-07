function cellArray = exhaust_display_fields(var, topfname)
% exhaust_disp Recursively collects metadata into a cell array.
% Each row is {fieldName, value}. The function uses a switch-case
% structure to handle different data types.

% function complete+optimised

cellArray = {};  % initialize cell array

switch class(var)
    case 'struct'
        % Process struct types: add section header
        if ~isempty(topfname)
            cellArray(end+1,:) = {topfname, '---SECTION START---'};
            topfname=sprintf('%s|',topfname);
        else
            
        end
        fields = fieldnames(var);

        if isempty(var)
            % If the struct is empty, list available field names.
            for k = 1:length(fields)
                cellArray(end+1,:) = {sprintf('%s%s', topfname, fields{k}), ''}; %#ok<AGROW>
            end
        else
            for n = 1:numel(var)
                if n > 1
                    % Divider for multiple array elements
                    cellArray(end+1,:) = {topfname, repmat('-', 1, 50)};%#ok<AGROW>
                end
                for k = 1:length(fields)
                    fieldName = fields{k};
                    subResult = exhaust_display_fields(var(n).(fieldName), sprintf('%s%s', topfname, fieldName));
                    if isempty(subResult)
                        cellArray(end+1,:) = {sprintf('%s|%s', topfname, fieldName), '*empty*'};%#ok<AGROW>
                    else
                        cellArray = [cellArray; subResult];  %#ok<AGROW>
                    end
                end
            end
        end
        % Add section footer
        if ~isempty(topfname)
            cellArray(end+1,:) = {topfname, '---SECTION END---'};
        end

    case 'cell'
        % Process cell arrays: recursively process each cell element
        for i = 1:numel(var)
            cellArray = [cellArray; exhaust_display_fields(var{i}, sprintf('%s{%d}', topfname, i))];  %#ok<AGROW>
        end

    case 'char'
        % For character arrays, return only the first line
        temp = regexp(var, '[^\n]*', 'match');
        if ~isempty(temp)
            var = temp{1};
        end
        cellArray = {topfname, var};

    otherwise
        % For any other type, simply return the value as-is.
        cellArray = {topfname, var};
end
end
