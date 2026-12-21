# Rebuild individual environments without editing any Conda installation.
param(
    [Parameter(Mandatory)][ValidateSet('headroom','markets','rewrite-ai-authorship','netrl')][string]$Name,
    [string]$NetrlPath = "$HOME\Research\netrl",
    [string]$HeadroomWheel
)
$ErrorActionPreference = 'Stop'
$target = Join-Path "$env:LOCALAPPDATA\uv\envs" $Name
switch ($Name) {
    'netrl' {
        $version = '3.12'
        $project = Join-Path $NetrlPath 'pyproject.toml'
        if (!(Test-Path -LiteralPath $project)) { throw "Missing $project" }
        $packages = @(
            '--only-binary', ':all:', '-r', $project, '--extra', 'dev', '--extra', 'backend', '--extra', 'database',
            'torch @ https://download.pytorch.org/whl/cu124/torch-2.4.1%2Bcu124-cp312-cp312-win_amd64.whl', 'torch-scatter==2.1.2+pt24cu124', 'torch-sparse==0.6.18+pt24cu124',
            'torch-geometric==2.6.1', 'numpy==2.3.3', 'streamlit', 'huggingface-hub',
            '--find-links', 'https://data.pyg.org/whl/torch-2.4.0+cu124.html'
        )
        $test = 'import torch, torch_geometric, torch_sparse, torch_scatter, gymnasium, fastapi; print(torch.__version__, torch.version.cuda)'
    }
    'markets' {
        $version = '3.9'
        $packages = @(
            'arch==7.2.0', 'numpy==1.26.4', 'pandas==2.2.2', 'scipy==1.13.1',
            'scikit-learn==1.6.1', 'tslearn==0.6.3', 'numba==0.58.1', 'emd==0.8.1',
            'h5py==3.12.1', 'matplotlib==3.9.4', 'seaborn==0.13.2', 'ipdb', 'pyyaml',
            'rapidfuzz==3.12.1', 'pypdf==6.0.0', 'python-Levenshtein', 'dcor'
        )
        $test = 'import arch, numpy, pandas, scipy, sklearn, tslearn, emd, h5py, matplotlib, seaborn, Levenshtein, rapidfuzz, pypdf, dcor'
    }
    'headroom' {
        $version = '3.12'
        $source = $HeadroomWheel ? $HeadroomWheel : 'headroom-ai==0.27.0'
        $packages = @($source,'litellm==1.89.3','uvicorn==0.49.0','tiktoken==0.13.0')
        $test = 'import headroom, uvicorn, tiktoken'
    }
    'rewrite-ai-authorship' {
        $version = '3.14'
        $packages = @()
        $test = 'import sys; print(sys.version)'
    }
}
if (Test-Path -LiteralPath $target) { throw "Already exists: $target" }
uv venv --managed-python --python $version --seed -- $target
if ($LASTEXITCODE) { throw "Could not create $target" }
$python = Join-Path $target 'Scripts\python.exe'
if ($packages.Count) {
    uv pip install --python $python @packages
    if ($LASTEXITCODE) { throw "Incomplete environment: $target" }
}
if ($Name -eq 'netrl') {
    # Keep the working checkout importable without building in the project folder.
    (Resolve-Path -LiteralPath $NetrlPath).Path |
        Set-Content -LiteralPath "$target\Lib\site-packages\netrl-checkout.pth" -Encoding utf8
}
uv pip check --python $python
if ($LASTEXITCODE) { throw 'Dependency check failed' }
& $python -c $test
if ($LASTEXITCODE) { throw 'Import check failed' }
