#!/bin/bash

# Audio Fraud Detection System Runner Script

# Set default parameters
DATASET_TYPE="LA"  # LA or PA
FEATURE_TYPE="mfcc"  # mfcc, melspectrogram, or raw
MODEL_TYPE="lcnn"  # lcnn, resnet, or rawcnn

# Function to display help message
show_help() {
    echo "Audio Fraud Detection System"
    echo "Usage: ./run.sh <mode> [options]"
    echo ""
    echo "Modes:"
    echo "  preprocess  - Preprocess the dataset and extract features"
    echo "  train       - Train a model"
    echo "  evaluate    - Evaluate a trained model"
    echo "  detect      - Run real-time detection on an audio file"
    echo "  demo        - Run the demo script"
    echo "  help        - Show this help message"
    echo ""
    echo "Options:"
    echo "  --dataset-type <type>  - Dataset type (LA or PA) [default: $DATASET_TYPE]"
    echo "  --feature-type <type>  - Feature type (mfcc, melspectrogram, or raw) [default: $FEATURE_TYPE]"
    echo "  --model-type <type>    - Model type (lcnn, resnet, or rawcnn) [default: $MODEL_TYPE]"
    echo "  --checkpoint <path>    - Path to model checkpoint (required for evaluate, detect, and demo modes)"
    echo "  --input-file <path>    - Path to input audio file (required for detect and demo modes)"
    echo "  --visualize            - Visualize audio waveform and spectrogram (for demo mode)"
    echo ""
    echo "Examples:"
    echo "  ./run.sh preprocess --dataset-type LA --feature-type mfcc"
    echo "  ./run.sh train --dataset-type LA --feature-type mfcc --model-type lcnn"
    echo "  ./run.sh evaluate --checkpoint ./output/models/best_model.pth"
    echo "  ./run.sh detect --checkpoint ./output/models/best_model.pth --input-file ./test_audio.flac"
    echo "  ./run.sh demo --checkpoint ./output/models/best_model.pth --input-file ./test_audio.flac --visualize"
}

# Parse command line arguments
MODE="help"
CHECKPOINT=""
INPUT_FILE=""
VISUALIZE=""

if [ $# -gt 0 ]; then
    MODE=$1
    shift
    
    while [ $# -gt 0 ]; do
        case "$1" in
            --dataset-type)
                DATASET_TYPE="$2"
                shift 2
                ;;
            --feature-type)
                FEATURE_TYPE="$2"
                shift 2
                ;;
            --model-type)
                MODEL_TYPE="$2"
                shift 2
                ;;
            --checkpoint)
                CHECKPOINT="$2"
                shift 2
                ;;
            --input-file)
                INPUT_FILE="$2"
                shift 2
                ;;
            --visualize)
                VISUALIZE="--visualize"
                shift
                ;;
            *)
                echo "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
fi

# Set paths
BASE_DIR=$(dirname "$(readlink -f "$0")")
# For macOS compatibility
if [[ "$(uname)" == "Darwin" ]]; then
    BASE_DIR=$(cd "$(dirname "$0")" && pwd)
fi
# For macOS compatibility
if [[ "$(uname)" == "Darwin" ]]; then
    BASE_DIR=$(cd "$(dirname "$0")" && pwd)
fi
DATA_DIR="$BASE_DIR/$DATASET_TYPE"
PROTOCOL_DIR="$DATA_DIR/$DATASET_TYPE/ASVspoof2019_${DATASET_TYPE}_cm_protocols"
AUDIO_DIR="$DATA_DIR/$DATASET_TYPE"
OUTPUT_DIR="$BASE_DIR/output"
FEATURES_DIR="$OUTPUT_DIR/features"
MODELS_DIR="$OUTPUT_DIR/models"
RESULTS_DIR="$OUTPUT_DIR/results"

# Create directories if they don't exist
mkdir -p "$OUTPUT_DIR" "$FEATURES_DIR" "$MODELS_DIR" "$RESULTS_DIR"

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    echo "Error: Python is not installed or not in PATH. Please install Python and try again."
    exit 1
fi

# Execute the appropriate command based on the mode
case "$MODE" in
    preprocess)
        echo "Preprocessing dataset..."
        python3 "$BASE_DIR/src/preprocess_dataset.py" \
            --dataset_dir "$AUDIO_DIR" \
            --output_dir "$FEATURES_DIR" \
            --dataset_type "$DATASET_TYPE" \
            --feature_type "$FEATURE_TYPE"
        ;;
    train)
        echo "Training model..."
        python3 "$BASE_DIR/src/main.py" \
            --mode train \
            --dataset_type "$DATASET_TYPE" \
            --feature_type "$FEATURE_TYPE" \
            --model_type "$MODEL_TYPE" \
            --protocol_dir "$PROTOCOL_DIR" \
            --audio_dir "$AUDIO_DIR" \
            --output_dir "$MODELS_DIR"
        ;;
    evaluate)
        if [ -z "$CHECKPOINT" ]; then
            echo "Error: Checkpoint path is required for evaluate mode."
            exit 1
        fi
        echo "Evaluating model..."
        python3 "$BASE_DIR/src/main.py" \
            --mode evaluate \
            --dataset_type "$DATASET_TYPE" \
            --feature_type "$FEATURE_TYPE" \
            --model_type "$MODEL_TYPE" \
            --protocol_dir "$PROTOCOL_DIR" \
            --audio_dir "$AUDIO_DIR" \
            --checkpoint "$CHECKPOINT" \
            --output_dir "$RESULTS_DIR"
        ;;
    detect)
        if [ -z "$CHECKPOINT" ]; then
            echo "Error: Checkpoint path is required for detect mode."
            exit 1
        fi
        if [ -z "$INPUT_FILE" ]; then
            echo "Error: Input audio file is required for detect mode."
            exit 1
        fi
        echo "Running real-time detection..."
        python3 "$BASE_DIR/src/main.py" \
            --mode detect \
            --model_type "$MODEL_TYPE" \
            --feature_type "$FEATURE_TYPE" \
            --checkpoint "$CHECKPOINT" \
            --input_file "$INPUT_FILE"
        ;;
    demo)
        if [ -z "$CHECKPOINT" ]; then
            echo "Error: Checkpoint path is required for demo mode."
            exit 1
        fi
        if [ -z "$INPUT_FILE" ]; then
            echo "Error: Input audio file is required for demo mode."
            exit 1
        fi
        echo "Running demo..."
        python3 "$BASE_DIR/src/demo.py" \
            --model_path "$CHECKPOINT" \
            --model_type "$MODEL_TYPE" \
            --feature_type "$FEATURE_TYPE" \
            --input_file "$INPUT_FILE" \
            --output_dir "$RESULTS_DIR" \
            $VISUALIZE
        ;;
    *)
        show_help
        ;;
esac