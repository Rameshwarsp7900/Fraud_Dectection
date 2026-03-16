# Evaluate a model trained on combined dataset on both LA and PA datasets separately

# Set paths
$BASE_DIR = $PSScriptRoot
$OUTPUT_DIR = Join-Path $BASE_DIR "output"
$MODELS_DIR = Join-Path $OUTPUT_DIR "models"
$RESULTS_DIR = Join-Path $OUTPUT_DIR "results"

# Create directories if they don't exist
if (-not (Test-Path $RESULTS_DIR)) { New-Item -ItemType Directory -Path $RESULTS_DIR | Out-Null }

# Get the latest model checkpoint
$checkpoint = Get-ChildItem -Path $MODELS_DIR -Filter "best_model*.pth" | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName

if (-not $checkpoint) {
    Write-Host "Error: No model checkpoint found in $MODELS_DIR"
    exit 1
}

Write-Host "Using model checkpoint: $checkpoint"

# Choose your feature type and model type (should match what was used for training)
$feature_type = "mfcc"
$model_type = "lcnn"

# Step 1: Evaluate on LA dataset
Write-Host "\nStep 1: Evaluating model on LA dataset..."
.\run.ps1 -mode evaluate -dataset_type LA -feature_type $feature_type -model_type $model_type -checkpoint $checkpoint

# Step 2: Evaluate on PA dataset
Write-Host "\nStep 2: Evaluating model on PA dataset..."
.\run.ps1 -mode evaluate -dataset_type PA -feature_type $feature_type -model_type $model_type -checkpoint $checkpoint

Write-Host "\nEvaluation complete! Results have been saved to: $RESULTS_DIR"