# Instala a tradução PT-BR trocando SOMENTE a coluna traduzida do maingame.csv dentro do
# cache.psarc do próprio usuário. Todo o resto do cache (inclusive a lista de músicas do disco,
# que muda entre as edições do jogo) é copiado byte a byte.
param(
    [string]$Jogo,       # pasta do Rocksmith2014; se omitida, é procurada na Steam
    [switch]$SemPausa
)
$ErrorActionPreference = 'Stop'

Add-Type -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Security.Cryptography;
using System.Text;

public class PsarcPtBr {
    static readonly byte[] Key = Hex("C53DB23870A1A2F71CAE64061FDD0E1157309DC85204D4C5BFDF25090DF2572C");
    static readonly byte[] IV  = Hex("E915AA018FEF71FC508132E4BB4CEB42");
    class Entry { public byte[] Md5; public int Z; public long Len, Off; public byte[][] Blocks; }

    byte[] header; int blockSize; List<Entry> entries = new List<Entry>();
    public string[] Names;

    static byte[] Hex(string s) {
        byte[] b = new byte[s.Length / 2];
        for (int i = 0; i < b.Length; i++) b[i] = Convert.ToByte(s.Substring(2 * i, 2), 16);
        return b;
    }
    static long BE(byte[] b, int o, int n) { long v = 0; for (int i = 0; i < n; i++) v = v << 8 | b[o + i]; return v; }
    static void PutBE(byte[] b, int o, int n, long v) { for (int i = n - 1; i >= 0; i--) { b[o + i] = (byte)v; v >>= 8; } }

    static byte[] Crypt(byte[] data, bool encrypt) {
        byte[] pad = new byte[(data.Length + 15) / 16 * 16];
        Array.Copy(data, pad, data.Length);
        using (RijndaelManaged aes = new RijndaelManaged()) {
            aes.KeySize = 256; aes.BlockSize = 128; aes.FeedbackSize = 128;
            aes.Mode = CipherMode.CFB; aes.Padding = PaddingMode.None;
            using (ICryptoTransform t = encrypt ? aes.CreateEncryptor(Key, IV) : aes.CreateDecryptor(Key, IV))
                pad = t.TransformFinalBlock(pad, 0, pad.Length);
        }
        Array.Resize(ref pad, data.Length);
        return pad;
    }

    public PsarcPtBr(string path) {
        byte[] f = File.ReadAllBytes(path);
        if (f.Length < 32 || Encoding.ASCII.GetString(f, 0, 4) != "PSAR" || Encoding.ASCII.GetString(f, 8, 4) != "zlib"
            || BE(f, 16, 4) != 30 || BE(f, 24, 4) != 65536 || BE(f, 28, 4) != 4)
            throw new InvalidDataException("cache.psarc em formato inesperado ou corrompido.");
        header = new byte[32]; Array.Copy(f, header, 32);
        int tocLen = (int)BE(f, 12, 4), n = (int)BE(f, 20, 4);
        blockSize = 65536;
        byte[] toc = new byte[tocLen - 32]; Array.Copy(f, 32, toc, 0, toc.Length);
        toc = Crypt(toc, false);
        int zBase = n * 30;
        for (int i = 0; i < n; i++) {
            Entry e = new Entry();
            e.Md5 = new byte[16]; Array.Copy(toc, i * 30, e.Md5, 0, 16);
            e.Z = (int)BE(toc, i * 30 + 16, 4); e.Len = BE(toc, i * 30 + 20, 5); e.Off = BE(toc, i * 30 + 25, 5);
            e.Blocks = new byte[(e.Len + blockSize - 1) / blockSize][];
            long p = e.Off;
            for (int b = 0; b < e.Blocks.Length; b++) {
                int size = (int)BE(toc, zBase + 2 * (e.Z + b), 2);
                if (size == 0) size = blockSize;
                e.Blocks[b] = new byte[size]; Array.Copy(f, p, e.Blocks[b], 0, size); p += size;
            }
            entries.Add(e);
        }
        Names = Encoding.ASCII.GetString(Get(0)).Split('\n');
        if (Names.Length != n - 1) throw new InvalidDataException("Lista de arquivos do cache.psarc inconsistente.");
    }

    public int Index(string name) {
        int i = Array.IndexOf(Names, name);
        if (i < 0) throw new InvalidDataException(name + " não encontrado no cache.psarc.");
        return i + 1;
    }

    public byte[] Get(int index) {
        Entry e = entries[index];
        MemoryStream o = new MemoryStream();
        for (int b = 0; b < e.Blocks.Length; b++) {
            byte[] d = e.Blocks[b];
            long want = Math.Min(blockSize, e.Len - o.Length);
            if (d.Length == want) { o.Write(d, 0, d.Length); continue; }   // bloco sem compressão
            using (DeflateStream z = new DeflateStream(new MemoryStream(d, 2, d.Length - 2), CompressionMode.Decompress)) z.CopyTo(o);
        }
        if (o.Length != e.Len) throw new InvalidDataException("Entrada " + index + " do cache.psarc corrompida.");
        return o.ToArray();
    }

    // Os 7z já são comprimidos: grava em blocos sem compressão, como o formato permite.
    public void Set(int index, byte[] data) {
        Entry e = entries[index];
        e.Len = data.Length; e.Blocks = new byte[(data.Length + blockSize - 1) / blockSize][];
        for (int b = 0; b < e.Blocks.Length; b++) {
            int size = Math.Min(blockSize, data.Length - b * blockSize);
            e.Blocks[b] = new byte[size]; Array.Copy(data, b * blockSize, e.Blocks[b], 0, size);
        }
    }

    public void Save(string path) {
        int blocks = 0; foreach (Entry e in entries) blocks += e.Blocks.Length;
        int zBase = entries.Count * 30, z = 0;
        byte[] toc = new byte[zBase + 2 * blocks];
        long off = 32 + toc.Length;
        for (int i = 0; i < entries.Count; i++) {
            Entry e = entries[i];
            Array.Copy(e.Md5, 0, toc, i * 30, 16);
            PutBE(toc, i * 30 + 16, 4, z); PutBE(toc, i * 30 + 20, 5, e.Len); PutBE(toc, i * 30 + 25, 5, off);
            foreach (byte[] b in e.Blocks) { PutBE(toc, zBase + 2 * z++, 2, b.Length % blockSize); off += b.Length; }
        }
        byte[] h = (byte[])header.Clone(); PutBE(h, 12, 4, 32 + toc.Length);
        toc = Crypt(toc, true);
        using (FileStream s = File.Create(path)) {
            s.Write(h, 0, 32); s.Write(toc, 0, toc.Length);
            foreach (Entry e in entries) foreach (byte[] b in e.Blocks) s.Write(b, 0, b.Length);
        }
    }
}
"@

$utf8 = New-Object System.Text.UTF8Encoding($false, $true)

function Find-Jogo {
    $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath
    if ($steam) {
        $libs = @($steam)
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            $libs += [regex]::Matches([IO.File]::ReadAllText($vdf), '"path"\s+"([^"]+)"') |
                ForEach-Object { $_.Groups[1].Value -replace '\\\\', '\' }
        }
        foreach ($lib in $libs) {
            $p = [IO.Path]::Combine($lib, 'steamapps\common\Rocksmith2014')
            if ([IO.File]::Exists([IO.Path]::Combine($p, 'cache.psarc'))) { return $p }
        }
    }
    return (Read-Host 'Jogo não encontrado. Cole o caminho da pasta Rocksmith2014').Trim(' "')
}

function Invoke-7za([string]$Pasta, [string[]]$Argumentos) {
    Push-Location -LiteralPath $Pasta
    try { $saida = & $script:7za @Argumentos } finally { Pop-Location }
    if ($LASTEXITCODE -ne 0) { throw "7-Zip falhou ($LASTEXITCODE): $($saida -join ' ')" }
}

# Extrai cache4.7z para $Pasta e devolve o texto do maingame.csv
function Read-Csv4($Psarc, [string]$Pasta) {
    New-Item -ItemType Directory -Force $Pasta | Out-Null
    [IO.File]::WriteAllBytes((Join-Path $Pasta 'cache4.7z'), $Psarc.Get($Psarc.Index('cache4.7z')))
    Invoke-7za $Pasta @('x', '-y', 'cache4.7z', 'localization\maingame.csv')
    return $utf8.GetString([IO.File]::ReadAllBytes((Join-Path $Pasta 'localization\maingame.csv')))
}

# "Convidar um amigo" (ID 5857) só existe em um cache já traduzido
function Test-Traduzido([string]$Csv) { return $Csv -match '(?m)^5857,[^,]*,[^,]*,Convidar um amigo,' }

$temp = Join-Path ([IO.Path]::GetTempPath()) ('rs2014ptbr_' + [guid]::NewGuid().ToString('N'))
$codigo = 0
try {
    $script:7za = Join-Path $PSScriptRoot '7zip\7za.exe'
    $csvPt = @("$PSScriptRoot\maingame.csv", "$PSScriptRoot\..\maingame.csv") | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if (-not $csvPt -or -not (Test-Path -LiteralPath $script:7za)) { throw 'Arquivos do instalador faltando. Extraia o ZIP inteiro antes de executar.' }

    if (-not $Jogo) { $Jogo = Find-Jogo }
    $cache = Join-Path $Jogo 'cache.psarc'
    $backup = "$cache.backup"
    if (-not (Test-Path -LiteralPath $cache)) { throw "cache.psarc não encontrado em: $Jogo" }
    if (Get-Process Rocksmith2014 -ErrorAction SilentlyContinue) { throw 'Feche o Rocksmith 2014 antes de instalar.' }
    Write-Host "Jogo: $Jogo"

    Write-Host 'Lendo o cache do jogo...'
    $psarc = New-Object PsarcPtBr $cache
    $texto = Read-Csv4 $psarc "$temp\atual"
    $jaTraduzido = $false
    if (Test-Traduzido $texto) {
        # Um cache traduzido pode ter vindo de outra edição do jogo: a base tem de ser o original do usuário.
        $semOriginal = "Este cache.psarc já está traduzido e não achei o original (cache.psarc.backup).`n" +
            "Restaure o seu cache.psarc original (ou, na Steam: Propriedades > Arquivos instalados > Verificar integridade) e execute de novo."
        if (-not (Test-Path -LiteralPath $backup)) { throw $semOriginal }
        $psarc = New-Object PsarcPtBr $backup
        $texto = Read-Csv4 $psarc "$temp\original"
        if (Test-Traduzido $texto) { throw $semOriginal }
        $jaTraduzido = $true
        Write-Host 'Tradução anterior encontrada: usando cache.psarc.backup como base.'
    }

    Write-Host 'Aplicando a tradução...'
    $pt = @{}
    foreach ($linha in $utf8.GetString([IO.File]::ReadAllBytes($csvPt)).TrimStart([char]0xFEFF) -split "`r?`n") {
        if (-not $linha) { continue }
        $c = $linha.Split(',')
        if ($c.Count -ne 9 -or $c[3].Contains('"')) { throw "Linha inválida na tradução (ID $($c[0])): vírgula ou aspas duplas." }
        $pt[$c[0]] = $c[3]
    }
    $linhas = $texto -split "`n"
    $total = 0; $feitas = 0
    for ($i = 0; $i -lt $linhas.Count; $i++) {
        if (-not $linhas[$i].Trim()) { continue }
        $total++
        $c = $linhas[$i].Split(',')
        if ($c.Count -ne 9) { throw "maingame.csv do jogo em formato inesperado (linha $($i + 1))." }
        if ($pt.ContainsKey($c[0])) { $c[3] = $pt[$c[0]]; $linhas[$i] = $c -join ','; $feitas++ }
    }
    if ($total -eq 0 -or $feitas / $total -lt 0.9) { throw "Versão do jogo incompatível: só $feitas de $total textos reconhecidos." }
    $novoCsv = $utf8.GetBytes($linhas -join "`n")

    $trab = "$temp\novo"
    New-Item -ItemType Directory -Force "$trab\localization" | Out-Null
    [IO.File]::WriteAllBytes("$trab\localization\maingame.csv", $novoCsv)
    $i4 = $psarc.Index('cache4.7z')
    [IO.File]::WriteAllBytes("$trab\cache4.7z", $psarc.Get($i4))
    # Atualização in-place: os demais arquivos do cache4.7z não podem ser recomprimidos (ver AGENTS.md)
    Invoke-7za $trab @('u', 'cache4.7z', 'localization\maingame.csv', '-m0=lzma:d=23')
    $novo7z = [IO.File]::ReadAllBytes("$trab\cache4.7z")

    $sha = [Security.Cryptography.SHA256]::Create()
    $hashes = @(0..$psarc.Names.Count | ForEach-Object { [BitConverter]::ToString($sha.ComputeHash($psarc.Get($_))) })
    $hashes[$i4] = [BitConverter]::ToString($sha.ComputeHash($novo7z))
    $psarc.Set($i4, $novo7z)
    $novoCache = "$cache.novo"
    $psarc.Save($novoCache)

    Write-Host 'Conferindo o arquivo gerado...'
    $conf = New-Object PsarcPtBr $novoCache
    foreach ($i in 0..$conf.Names.Count) {
        if ([BitConverter]::ToString($sha.ComputeHash($conf.Get($i))) -ne $hashes[$i]) { throw "Falha na conferência da entrada $i." }
    }
    if ((Read-Csv4 $conf "$temp\conf") -cne $utf8.GetString($novoCsv)) { throw 'Falha na conferência do maingame.csv.' }

    if (-not $jaTraduzido) {
        # Backup diferente já existente nunca é apagado, só renomeado
        if ((Test-Path -LiteralPath $backup) -and (Get-FileHash -LiteralPath $backup).Hash -ne (Get-FileHash -LiteralPath $cache).Hash) {
            Move-Item -LiteralPath $backup "$backup.$(Get-Date -Format yyyyMMddHHmmss)"
        }
        Copy-Item -LiteralPath $cache $backup -Force
    }
    Move-Item -LiteralPath $novoCache $cache -Force

    # O RSMods injeta o próprio maingame.csv: precisa ser igual ao do cache
    $mods = Join-Path $Jogo 'RSMods\CustomMods'
    if (Test-Path -LiteralPath $mods) {
        $m = Join-Path $mods 'maingame.csv'
        if ((Test-Path -LiteralPath $m) -and -not (Test-Path -LiteralPath "$m.backup")) { Copy-Item -LiteralPath $m "$m.backup" }
        [IO.File]::WriteAllBytes($m, $novoCsv)
        Write-Host 'RSMods sincronizado.'
    }

    Write-Host "`nPronto! $feitas de $total textos aplicados." -ForegroundColor Green
    Write-Host 'Original guardado em cache.psarc.backup.'
    Write-Host 'Na Steam, deixe o idioma do jogo em Espanhol (Espanha).'
} catch {
    $codigo = 1
    Write-Host "`nNÃO INSTALADO: $($_.Exception.Message)" -ForegroundColor Red
} finally {
    if ($novoCache -and (Test-Path -LiteralPath $novoCache)) { Remove-Item -LiteralPath $novoCache -Force }
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force }
}
if (-not $SemPausa) { Read-Host "`nPressione Enter para sair" | Out-Null }
exit $codigo