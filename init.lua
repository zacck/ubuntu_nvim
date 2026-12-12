if vim.tbl_islist == nil then
    vim.tbl_islist = vim.islist or function(t)
        if type(t) ~= "table" then
            return false
        end

        local count = 0
        for k in pairs(t) do
            if type(k) ~= "number" or k < 1 or k % 1 ~= 0 then
                return false
            end
            count = count + 1
        end

        return count == #t
    end
end

require("zacck.packer")
require("zacck.init")
vim.opt.number = true
vim.opt.relativenumber = true
