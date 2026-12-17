// node build/bundle.js  -> dist/script.lua (todos os modulos num arquivo so)
const fs=require("fs"),path=require("path");
const root=path.join(__dirname,"..");
const ORDER=["core","interface","components","hitbox","esp","farm","misc","tools","tabs","unload"];
let o="-- Fusion Hub bundle (Volleyball Legends)\nlocal F = {}\nlocal M = {}\n";
for(const n of ORDER){
  const src=fs.readFileSync(path.join(root,n+".lua"),"utf8");
  o+=`M["${n}"] = (function()\n${src}\nend)()\n`;
}
o+=`local ORDER = {${ORDER.map(n=>`"${n}"`).join(",")}}
for _, name in ipairs(ORDER) do
    local ok, e = pcall(M[name], F)
    if not ok then
        warn("[FUSION] falha no modulo '" .. name .. "': " .. tostring(e))
        local U = F.UIX
        if U then
            for _, k in ipairs({"hitboxCleanup","espCleanup","farmCleanup","miscCleanup"}) do if U[k] then pcall(U[k]) end end
            if U.screen then pcall(function() U.screen:Destroy() end) end
        end
        if F.conns then for _, c in ipairs(F.conns) do pcall(function() c:Disconnect() end) end end
        return
    end
    if name == "interface" then pcall(function() F.float.Visible = false end) end
end
pcall(function() F.float.Visible = true end)
`;
fs.mkdirSync(path.join(root,"dist"),{recursive:true});
fs.writeFileSync(path.join(root,"dist/script.lua"),o);
console.log("bytes",o.length);
