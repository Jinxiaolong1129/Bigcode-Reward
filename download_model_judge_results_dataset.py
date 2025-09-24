#!/usr/bin/env python3
"""
Dataset Download Script for Judge Results

This script downloads the Bruce-Jin/judge-results-dataset from Hugging Face Hub
and saves it as JSONL files for further processing and analysis.

The dataset contains judge results and evaluations that can be used for
model performance analysis and comparison studies.
"""

import json
import os
from datasets import load_dataset


def main():
    """
    Download and process the Bruce-Jin/judge-results-dataset.
    
    This function:
    1. Downloads the dataset from Hugging Face Hub
    2. Displays basic dataset information and statistics
    3. Saves the dataset to local JSONL files
    
    Returns:
        Dataset: The downloaded dataset object, or None if download fails
    """
    print("Downloading Bruce-Jin/judge-results-dataset...")
    
    try:
        # Load the dataset from Hugging Face Hub
        dataset = load_dataset("Bruce-Jin/judge-results-dataset")
        
        print("Dataset downloaded successfully!")
        print(f"Dataset info: {dataset}")
        
        # Display basic information about the dataset structure
        if hasattr(dataset, 'keys'):
            print(f"Available splits: {list(dataset.keys())}")
            
            # Iterate through each split to show detailed information
            for split_name in dataset.keys():
                split_data = dataset[split_name]
                print(f"{split_name} split: {len(split_data)} examples")
                
                # Display column names if available
                if hasattr(split_data, 'column_names'):
                    print(f"  Columns: {split_data.column_names}")
                
                # Show the structure of the first example
                if len(split_data) > 0:
                    print(f"  First example keys: {list(split_data[0].keys())}")
        
        # Save the dataset to JSONL format for local processing
        save_to_jsonl(dataset)
        
        return dataset
        
    except Exception as e:
        print(f"Error downloading dataset: {e}")
        return None

def save_to_jsonl(dataset):
    """
    Save dataset splits to JSONL files in the local filesystem.
    
    This function creates a directory structure and saves each dataset split
    as a separate JSONL file. Each line in the JSONL file contains one
    JSON-encoded example from the dataset.
    
    Args:
        dataset: The dataset object to save, either with splits or as a single dataset
    """
    # Define output directory for the judge results dataset
    output_dir = "data/judge_results_dataset"
    os.makedirs(output_dir, exist_ok=True)
    
    print(f"\nSaving dataset to JSONL files in '{output_dir}' directory...")
    
    # Handle datasets with multiple splits
    if hasattr(dataset, 'keys'):
        for split_name in dataset.keys():
            split_data = dataset[split_name]
            output_file = os.path.join(output_dir, f"{split_name}.jsonl")
            
            print(f"Saving {split_name} split to {output_file}...")
            
            # Write each example as a JSON line
            with open(output_file, 'w', encoding='utf-8') as f:
                for example in split_data:
                    # Convert example to JSON string and write as a line
                    json_line = json.dumps(example, ensure_ascii=False)
                    f.write(json_line + '\n')
            
            print(f"  Saved {len(split_data)} examples to {output_file}")
    else:
        # Handle datasets without splits - save as single file
        output_file = os.path.join(output_dir, "dataset.jsonl")
        print(f"Saving dataset to {output_file}...")
        
        with open(output_file, 'w', encoding='utf-8') as f:
            for example in dataset:
                # Convert each example to JSON and write as a line
                json_line = json.dumps(example, ensure_ascii=False)
                f.write(json_line + '\n')
        
        print(f"  Saved {len(dataset)} examples to {output_file}")
    
    print(f"\nAll JSONL files saved in '{output_dir}' directory!")

if __name__ == "__main__":
    # Execute the main function when script is run directly
    dataset = main()