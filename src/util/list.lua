local M = {}

function M.filter(list, predicate)
    local i = 0
    local n = #list

    return function(_, _)
        while i < n do
            i = i + 1
            local value = list[i]

            if predicate(value) then
                return value
            end
        end

        return nil
    end
end

return M
