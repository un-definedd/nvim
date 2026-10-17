-- Use nushell or PowerShell instead of cmd.exe; also loaded wherever nu is the login shell
local shell
for _, executable in ipairs({ "nu", "pwsh", "powershell" }) do
	if vim.fn.executable(executable) == 1 then
		shell = executable
		break
	end
end

if not shell then
	return
end

vim.opt.shell = shell
vim.opt.shellquote = ""
vim.opt.shellxquote = ""

if shell == "nu" then
	vim.opt.shellcmdflag = "--stdin -c" -- --stdin lets filters like :%!^sort read the lines
	vim.opt.shellredir = "out+err> %s"
	vim.opt.shellpipe = "out+err> %s"
else
	vim.opt.shelltemp = false
	vim.opt.shellcmdflag =
		"-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();$PSDefaultParameterValues['Out-File:Encoding']='utf8';"
	if shell == "pwsh" then
		vim.opt.shellcmdflag:append("$PSStyle.OutputRendering='PlainText';")
	end
	vim.opt.shellredir = "> %s 2>&1"
	vim.opt.shellpipe = "> %s 2>&1"
end
