# Audio Fraud Detection System Runner Script

# Parse command line arguments
param (
    [string]$mode = "help",
    [string]$dataset_type = "LA",  # Options: LA, PA, combined
    [string]$feature_type = "mfcc",
    [string]$model_type = "lcnn",
    [string]$checkpoint = $null,
    [string]$input_file = $null,
    [switch]$visualize = $false
)

# Set paths
$BASE_DIR = $PSScriptRoot

if ($dataset_type -eq "combined") {
    # For combined dataset, we'll use LA as the base for protocol and audio directories
    # The combined processing will be handled by the Python scripts
    $DATA_DIR = Join-Path $BASE_DIR "LA"
    $PROTOCOL_DIR = Join-Path (Join-Path $DATA_DIR "LA") "ASVspoof2019_LA_cm_protocols"
    $AUDIO_DIR = Join-Path $DATA_DIR "LA"
} else {
    $DATA_DIR = Join-Path $BASE_DIR $dataset_type
    $PROTOCOL_DIR = Join-Path (Join-Path $DATA_DIR $dataset_type) "ASVspoof2019_${dataset_type}_cm_protocols"
    $AUDIO_DIR = Join-Path $DATA_DIR $dataset_type
}
$OUTPUT_DIR = Join-Path $BASE_DIR "output"
$FEATURES_DIR = Join-Path $OUTPUT_DIR "features"
$MODELS_DIR = Join-Path $OUTPUT_DIR "models"
$RESULTS_DIR = Join-Path $OUTPUT_DIR "results"

# Create directories if they don't exist
if (-not (Test-Path $OUTPUT_DIR)) { New-Item -ItemType Directory -Path $OUTPUT_DIR | Out-Null }
if (-not (Test-Path $FEATURES_DIR)) { New-Item -ItemType Directory -Path $FEATURES_DIR | Out-Null }
if (-not (Test-Path $MODELS_DIR)) { New-Item -ItemType Directory -Path $MODELS_DIR | Out-Null }
if (-not (Test-Path $RESULTS_DIR)) { New-Item -ItemType Directory -Path $RESULTS_DIR | Out-Null }

# Function to display help message
function Show-Help {
    Write-Host "Audio Fraud Detection System"
    Write-Host "Usage: .\run.ps1 -mode <mode> [options]"
    Write-Host ""
    Write-Host "Modes:"
    Write-Host "  preprocess  - Preprocess the dataset and extract features"
    Write-Host "  train       - Train a model"
    Write-Host "  evaluate    - Evaluate a trained model"
    Write-Host "  detect      - Run real-time detection on an audio file"
    Write-Host "  demo        - Run the demo script"
    Write-Host "  help        - Show this help message"
    Write-Host ""
    Write-Host "Options:"
    Write-Host "  -dataset_type <type>  - Dataset type (LA, PA, or combined) [default: LA]"
    Write-Host "  -feature_type <type>  - Feature type (mfcc, melspectrogram, or raw) [default: mfcc]"
    Write-Host "  -model_type <type>    - Model type (lcnn, resnet, or rawcnn) [default: lcnn]"
    Write-Host "  -checkpoint <path>    - Path to model checkpoint (required for evaluate, detect, and demo modes)"
    Write-Host "  -input_file <path>    - Path to input audio file (required for detect and demo modes)"
    Write-Host "  -visualize            - Visualize audio waveform and spectrogram (for demo mode)"
    Write-Host ""
    Write-Host "Examples:"
    Write-Host "  .\run.ps1 -mode preprocess -dataset_type LA -feature_type mfcc"
    Write-Host "  .\run.ps1 -mode train -dataset_type LA -feature_type mfcc -model_type lcnn"
    Write-Host "  .\run.ps1 -mode evaluate -checkpoint .\output\models\best_model.pth"
    Write-Host "  .\run.ps1 -mode detect -checkpoint .\output\models\best_model.pth -input_file .\test_audio.flac"
    Write-Host "  .\run.ps1 -mode demo -checkpoint .\output\models\best_model.pth -input_file .\test_audio.flac -visualize"
}

# Check if Python is installed
try {
    python --version | Out-Null
} catch {
    Write-Host "Error: Python is not installed or not in PATH. Please install Python and try again."
    exit 1
}

# Execute the appropriate command based on the mode
switch ($mode) {
    "preprocess" {
        Write-Host "Preprocessing dataset..."
        python .\src\preprocess_dataset.py `
            --dataset_dir "$AUDIO_DIR" `
            --output_dir "$FEATURES_DIR" `
            --dataset_type "$dataset_type" `
            --feature_type "$feature_type"
    }
    "train" {
        Write-Host "Training model..."
        python .\src\main.py `
            --mode train `
            --dataset_type "$dataset_type" `
            --feature_type "$feature_type" `
            --model_type "$model_type" `
            --protocol_dir "$PROTOCOL_DIR" `
            --audio_dir "$AUDIO_DIR" `
            --output_dir "$MODELS_DIR"
    }
    "evaluate" {
        if (-not $checkpoint) {
            Write-Host "Error: Checkpoint path is required for evaluate mode."
            exit 1
        }
        Write-Host "Evaluating model..."
        python .\src\main.py `
            --mode evaluate `
            --dataset_type "$dataset_type" `
            --feature_type "$feature_type" `
            --model_type "$model_type" `
            --protocol_dir "$PROTOCOL_DIR" `
            --audio_dir "$AUDIO_DIR" `
            --checkpoint "$checkpoint" `
            --output_dir "$RESULTS_DIR"
    }
    "detect" {
        if (-not $checkpoint) {
            Write-Host "Error: Checkpoint path is required for detect mode."
            exit 1
        }
        if (-not $input_file) {
            Write-Host "Error: Input audio file is required for detect mode."
            exit 1
        }
        Write-Host "Running real-time detection..."
        python .\src\main.py `
            --mode detect `
            --model_type "$model_type" `
            --feature_type "$feature_type" `
            --checkpoint "$checkpoint" `
            --input_file "$input_file"
    }
    "demo" {
        if (-not $checkpoint) {
            Write-Host "Error: Checkpoint path is required for demo mode."
            exit 1
        }
        if (-not $input_file) {
            Write-Host "Error: Input audio file is required for demo mode."
            exit 1
        }
        Write-Host "Running demo..."
        $visualize_arg = ""
        if ($visualize) {
            $visualize_arg = "--visualize"
        }
        python .\src\demo.py `
            --model_path "$checkpoint" `
            --model_type "$model_type" `
            --feature_type "$feature_type" `
            --input_file "$input_file" `
            --output_dir "$RESULTS_DIR" `
            $visualize_arg
    }
    default {
        Show-Help
    }
}