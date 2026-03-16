# Audio Spoofing Detection with Combined LA and PA Datasets

This document explains how to train and evaluate a model using both Logical Access (LA) and Physical Access (PA) datasets from ASVspoof2019.

## Overview

The system has been enhanced to support training on a combined dataset that includes both LA and PA audio files. This approach creates a more robust model that can detect various types of audio spoofing attacks.

## Directory Structure

The project expects the following directory structure:

```
Fraud_Dectection/
├── LA/
│   └── LA/
│       ├── ASVspoof2019_LA_cm_protocols/
│       ├── ASVspoof2019_LA_train/
│       ├── ASVspoof2019_LA_dev/
│       └── ASVspoof2019_LA_eval/
├── PA/
│   └── PA/
│       ├── ASVspoof2019_PA_cm_protocols/
│       ├── ASVspoof2019_PA_train/
│       ├── ASVspoof2019_PA_dev/
│       └── ASVspoof2019_PA_eval/
└── src/
    ├── preprocess_dataset.py
    ├── data_utils.py
    ├── train.py
    ├── evaluate.py
    └── main.py
```

## Training with Combined Dataset

To train a model using both LA and PA datasets, you can use the provided `train_combined.ps1` script:

```powershell
.\train_combined.ps1
```

This script will:
1. Preprocess both LA and PA datasets with the specified feature type
2. Train a model using the combined dataset

You can modify the feature type and model type in the script if needed.

## Evaluating the Combined Model

After training, you can evaluate the model on both LA and PA datasets separately using the `evaluate_combined.ps1` script:

```powershell
.\evaluate_combined.ps1
```

This script will:
1. Find the latest trained model checkpoint
2. Evaluate the model on the LA dataset
3. Evaluate the model on the PA dataset

## Manual Usage

You can also use the combined dataset option manually with the `run.ps1` script:

```powershell
# Preprocess combined dataset
.\run.ps1 -mode preprocess -dataset_type combined -feature_type mfcc

# Train on combined dataset
.\run.ps1 -mode train -dataset_type combined -feature_type mfcc -model_type lcnn

# Evaluate on specific dataset
.\run.ps1 -mode evaluate -dataset_type LA -feature_type mfcc -model_type lcnn -checkpoint .\output\models\best_model.pth
```

## Implementation Details

The combined dataset approach works by:

1. Preprocessing both LA and PA datasets separately but storing features in a common format
2. Creating a combined dataset class that merges data from both sources during training
3. Using the same model architecture but training it on the expanded dataset

This implementation allows the model to learn patterns from both types of spoofing attacks, making it more robust in real-world scenarios.