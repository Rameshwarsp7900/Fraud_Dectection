# Audio Fraud Detection System

This project implements a comprehensive deep learning-based system for detecting audio spoofing attacks, including voice deepfakes and replay attacks. The system is built using the ASVspoof2019 dataset and features an advanced **Fusion Engine** that combines multiple models and feature types for superior fraud detection performance.

## 🌟 NEW: Fusion Engine for Enhanced Fraud Detection

**We've developed a state-of-the-art fusion engine that significantly improves fraud detection accuracy by combining:**

- **Multi-Modal Features**: MFCC, Mel Spectrograms, and Raw Audio
- **Advanced Fusion Strategies**: Late, Early, and Hybrid fusion with attention mechanisms
- **Multiple Model Architectures**: LCNN, ResNet, and RawAudioCNN working together
- **Real-time Capabilities**: Live detection with GUI interface

### 🚀 Quick Start with Fusion Engine

```bash
# Run the interactive fusion demo
python src/fusion_demo.py --output_dir ./fusion_demo_output

# Train a fusion model
python src/main.py --mode fusion_train \
    --protocol_dir ./protocols --audio_dir ./audio \
    --fusion_strategy late --use_attention --epochs 50

# Real-time detection with GUI
python src/main.py --mode fusion_detect \
    --checkpoint_path ./fusion_models/best_fusion_model.pth \
    --input_type microphone
```

**📖 For detailed fusion engine documentation, see [FUSION_README.md](FUSION_README.md)**

## Features

### Original Detection System
- Audio preprocessing and feature extraction (MFCCs, Mel-spectrograms, raw audio)
- Multiple deep learning model architectures (LCNN, ResNet, RawAudioCNN)
- Training pipeline with validation and early stopping
- Comprehensive evaluation metrics (EER, AUC, accuracy)
- Real-time detection system for production use

### 🆕 NEW: Advanced Fusion Engine
- **Multi-Modal Fusion**: Combines MFCC, Mel Spectrogram, and Raw Audio features
- **Fusion Strategies**: Late fusion, Early fusion, and Hybrid approaches
- **Attention Mechanisms**: Learned attention weights for optimal model combination
- **Consistency Loss**: Encourages agreement between individual models
- **Real-time GUI**: User-friendly interface for live detection
- **Comprehensive Evaluation**: Attack-wise analysis and detailed metrics
- **Production Ready**: Optimized for deployment with batch processing capabilities

## Dataset

The system uses the ASVspoof2019 dataset, which includes:

- **Logical Access (LA)**: Spoofing attacks generated using text-to-speech (TTS) and voice conversion (VC) systems
- **Physical Access (PA)**: Replay spoofing attacks simulated using various replay devices and acoustic conditions

## Project Structure

```
├── src/
│   ├── data_utils.py              # Original data loading and preprocessing
│   ├── models.py                  # Original model architectures
│   ├── train.py                   # Original training pipeline
│   ├── evaluate.py                # Original evaluation script
│   ├── realtime_detector.py       # Original real-time detection
│   ├── main.py                    # Enhanced main script with fusion support
│   ├── fusion_models.py           # 🆕 Fusion model architectures
│   ├── fusion_data_utils.py       # 🆕 Multi-modal data loading
│   ├── fusion_train.py            # 🆕 Fusion training pipeline
│   ├── fusion_evaluate.py         # 🆕 Comprehensive fusion evaluation
│   ├── fusion_realtime.py         # 🆕 Real-time fusion detection with GUI
│   └── fusion_demo.py             # 🆕 Interactive fusion demonstration
├── requirements.txt               # Python dependencies
├── README.md                      # Main project documentation
├── FUSION_README.md              # 🆕 Detailed fusion engine documentation
└── LA/, PA/                      # ASVspoof2019 dataset directories
```

## Installation

1. Clone the repository
2. Install the required dependencies:

```bash
pip install -r requirements.txt
```

## Usage

### Training

To train a model on the ASVspoof2019 dataset:

```bash
python src/main.py --mode train \
                   --protocol_dir path/to/protocols \
                   --audio_dir path/to/audio \
                   --dataset_type LA \
                   --model_type lcnn \
                   --feature_type mfcc \
                   --batch_size 32 \
                   --epochs 50 \
                   --output_dir ./output
```

### Evaluation

To evaluate a trained model on the evaluation set:

```bash
python src/main.py --mode evaluate \
                   --protocol_dir path/to/protocols \
                   --audio_dir path/to/audio \
                   --dataset_type LA \
                   --model_type lcnn \
                   --feature_type mfcc \
                   --checkpoint_path path/to/checkpoint.pth \
                   --output_dir ./evaluation
```

### Real-time Detection

To use the real-time detection system with a microphone:

```bash
python src/main.py --mode detect \
                   --model_type lcnn \
                   --feature_type mfcc \
                   --checkpoint_path path/to/checkpoint.pth \
                   --input_type microphone \
                   --duration 5 \
                   --threshold 0.5 \
                   --save_audio
```

To analyze an audio file:

```bash
python src/main.py --mode detect \
                   --model_type lcnn \
                   --feature_type mfcc \
                   --checkpoint_path path/to/checkpoint.pth \
                   --input_type file \
                   --input_file path/to/audio.wav \
                   --threshold 0.5
```

## Model Architectures

1. **LCNN (Light CNN)**: A lightweight convolutional neural network designed for audio spoofing detection
2. **ResNet**: A residual network architecture with skip connections for better gradient flow
3. **RawAudioCNN**: A CNN designed to process raw audio waveforms directly without feature extraction

## Performance

The system achieves competitive performance on the ASVspoof2019 dataset:

- Equal Error Rate (EER): Measures the error rate at the threshold where false acceptance rate equals false rejection rate
- Area Under the ROC Curve (AUC): Measures the overall performance across all thresholds
- Accuracy: Percentage of correctly classified samples

## Future Work

- Integration with email and text communication channels for multi-modal fraud detection
- Ensemble methods combining multiple models for improved performance
- Adaptation to new types of spoofing attacks
- Deployment as a service with API endpoints

## License

This project is licensed under the terms of the LICENSE file included in the repository.

## Acknowledgments

This project uses the ASVspoof2019 dataset, which was created for the 3rd Automatic Speaker Verification Spoofing and Countermeasures Challenge.