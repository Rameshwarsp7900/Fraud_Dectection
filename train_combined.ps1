# Train a model using combined LA and PA datasets

# Set paths
$BASE_DIR = $PSScriptRoot
$OUTPUT_DIR = Join-Path $BASE_DIR "output"
$FEATURES_DIR = Join-Path $OUTPUT_DIR "features"
$MODELS_DIR = Join-Path $OUTPUT_DIR "models"

# Create directories if they don't exist
if (-not (Test-Path $OUTPUT_DIR)) { New-Item -ItemType Directory -Path $OUTPUT_DIR | Out-Null }
if (-not (Test-Path $FEATURES_DIR)) { New-Item -ItemType Directory -Path $FEATURES_DIR | Out-Null }
if (-not (Test-Path $MODELS_DIR)) { New-Item -ItemType Directory -Path $MODELS_DIR | Out-Null }

# Step 1: Preprocess both datasets and extract features
Write-Host "Step 1: Preprocessing LA and PA datasets..."
Write-Host "This will be done using the 'combined' dataset type option"

# Choose your feature type: mfcc, melspectrogram, or raw
$feature_type = "mfcc"

# Preprocess the combined dataset
.\run.ps1 -mode preprocess -dataset_type combined -feature_type $feature_type

# Step 2: Train the model using the combined dataset
Write-Host "\nStep 2: Training model on combined dataset..."

# Choose your model type: lcnn, resnet, or rawcnn
$model_type = "lcnn"

# Train the model
.\run.ps1 -mode train -dataset_type combined -feature_type $feature_type -model_type $model_type

Write-Host "\nTraining complete! The model has been trained on both LA and PA datasets."
Write-Host "The model is saved in: $MODELS_DIR"