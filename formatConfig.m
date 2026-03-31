% Run config and get struct
cfg = config();

% Flatten struct
[keys, values] = flattenStruct(cfg, '');

% Create table
T = table(keys, values, 'VariableNames', {'Parameter', 'Value'});

% Print for copy-paste
for i = 1:height(T)
    fprintf('%s\t%s\n', T.Parameter{i}, T.Value{i});
end

function [keys, values] = flattenStruct(s, prefix)

    keys = {};
    values = {};
    
    fn = fieldnames(s);
    
    for i = 1:numel(fn)
        field = fn{i};
        val = s.(field);
        
        if isempty(prefix)
            newKey = field;
        else
            newKey = [prefix '.' field];
        end
        
        if isstruct(val)
            [subKeys, subVals] = flattenStruct(val, newKey);
            keys = [keys; subKeys];
            values = [values; subVals];
        else
            keys{end+1,1} = newKey;
            
            if isnumeric(val) || islogical(val)
                values{end+1,1} = mat2str(val);
            elseif ischar(val) || isstring(val)
                values{end+1,1} = char(val);
            else
                values{end+1,1} = '[unsupported type]';
            end
        end
    end
end