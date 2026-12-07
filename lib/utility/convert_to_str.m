function str = convert_to_str(val)
% convert_to_str Converts input value to a string for display.
% Supports various data types using a switch-case structure.

% function complete+optimised

switch class(val)
    case {'double','single','int8','uint8','int16','uint16','int32','uint32','int64','uint64'}
        if numel(val) > 10
            str = sprintf('Numeric matrix of size %d x %d', size(val,1), size(val,2));
        else
            str = num2str(val);
        end

    case 'logical'
        if numel(val) > 10
            str = sprintf('Logical matrix of size %d x %d', size(val,1), size(val,2));
        else
            str = mat2str(val);
        end

    case 'cell'
        % Recursively convert each element in the cell array.
        convertedCells = cellfun(@convert_to_str, val, 'UniformOutput', false);
        str = strjoin(convertedCells, ', ');

    case 'char'
        str = val;
    case 'handle'
        str = val.Type;
    case 'matlab.graphics.axis.Axes'
        % for axis handle use its Tag
         str = val.Tag;

    case 'datetime'
        str = datestr(val);

    case 'duration'
        str = char(val);

    case 'function_handle'
        str = func2str(val);

    case 'categorical'
        if numel(val) > 10
            str = sprintf('Categorical array of size %d x %d', size(val,1), size(val,2));
        else
            str = char(val);
        end

    case 'table'
        str = sprintf('Table of size %d x %d', size(val,1), size(val,2));

    case 'timetable'
        str = sprintf('Timetable of size %d x %d', size(val,1), size(val,2));

    otherwise
        % For types that are not captured above, check for sparse and objects.
        if issparse(val)
            str = sprintf('Sparse matrix of size %d x %d', size(val,1), size(val,2));
        elseif isobject(val)
            try
                str = strtrim(evalc('disp(val)'));
            catch
                str = sprintf('Object of class %s', class(val));
            end
        else
            % Fallback conversion for any other types.
            str = mat2str(val);
        end
end
end
