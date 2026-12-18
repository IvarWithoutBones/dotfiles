--- Extra filetype mappings

vim.filetype.add({
    extension = {
        x = "linkerscript",
        ll = "llvm",
        plymouth = "ini",
        codespellrc = "ini",
        wgsl = "wgsl",
        vert = "glsl",
        tesc = "glsl",
        tese = "glsl",
        frag = "glsl",
        geom = "glsl",
        comp = "glsl",
        service = "systemd",
        nft = "conf", -- nftables
        ["rust-toolchain"] = "toml",
    },
    pattern = {
        [".*/rauc/files/.*%.conf"] = "ini",
        [".*/rauc/.*%.conf"] = "ini",
    },
})
