#!/usr/bin/env python3
"""
Dataset Download Script for BigCodeArena with Screenshots

This script downloads the Bruce-Jin/BigCodeArena-with-screenshots dataset from 
Hugging Face Hub and saves it as JSONL files with selective field filtering.

The dataset contains code arena battles with execution results and screenshots.
Large binary fields (screenshots, outputs, errors) are excluded during saving
to reduce file size while preserving the core evaluation data.
"""

import json
import os
from datasets import load_dataset


def main():
    """
    Download and process the Bruce-Jin/BigCodeArena-with-screenshots dataset.
    
    This function:
    1. Downloads the dataset from Hugging Face Hub
    2. Displays basic dataset information and statistics
    3. Saves the dataset to local JSONL files with field filtering
    
    Returns:
        Dataset: The downloaded dataset object, or None if download fails
    """
    print("Downloading Bruce-Jin/BigCodeArena-with-screenshots...")
    
    try:
        # Load the dataset from Hugging Face Hub
        dataset = load_dataset("Bruce-Jin/BigCodeArena-with-screenshots")
        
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
        
        # Save the dataset to JSONL format with field filtering
        save_to_jsonl(dataset)
        
        return dataset
        
    except Exception as e:
        print(f"Error downloading dataset: {e}")
        return None

def save_to_jsonl(dataset):
    """
    Save dataset splits to JSONL files with selective field filtering.
    
    This function creates a directory structure and saves each dataset split
    as a separate JSONL file. Large binary fields (screenshots, execution outputs,
    and error messages) are excluded to reduce file size while preserving
    the core evaluation and comparison data.
    
    Args:
        dataset: The dataset object to save, either with splits or as a single dataset
    """
    # Define output directory for the BigCodeArena dataset
    output_dir = "data/rewardbench"
    os.makedirs(output_dir, exist_ok=True)
    
    # Define fields to exclude from saving to reduce file size
    # These fields typically contain large binary data or verbose text
    exclude_fields = [
        'execution_screenshot_A', 'execution_output_A', 'execution_error_A',
        'execution_screenshot_B', 'execution_output_B', 'execution_error_B'
    ]
    
    print(f"\nSaving dataset to JSONL files in '{output_dir}' directory...")
    print(f"Excluding fields: {exclude_fields}")
    
    # Handle datasets with multiple splits
    if hasattr(dataset, 'keys'):
        for split_name in dataset.keys():
            split_data = dataset[split_name]
            output_file = os.path.join(output_dir, f"{split_name}.jsonl")
            
            print(f"Saving {split_name} split to {output_file}...")
            
            # Write each filtered example as a JSON line
            with open(output_file, 'w', encoding='utf-8') as f:
                for example in split_data:
                    # Filter out excluded fields to reduce file size
                    filtered_example = {k: v for k, v in example.items() if k not in exclude_fields}
                    # Convert filtered example to JSON string and write as a line
                    json_line = json.dumps(filtered_example, ensure_ascii=False)
                    f.write(json_line + '\n')
            
            print(f"  Saved {len(split_data)} examples to {output_file}")
    else:
        # Handle datasets without splits - save as single file
        output_file = os.path.join(output_dir, "dataset.jsonl")
        print(f"Saving dataset to {output_file}...")
        
        with open(output_file, 'w', encoding='utf-8') as f:
            for example in dataset:
                # Filter out excluded fields to reduce file size
                filtered_example = {k: v for k, v in example.items() if k not in exclude_fields}
                # Convert filtered example to JSON and write as a line
                json_line = json.dumps(filtered_example, ensure_ascii=False)
                f.write(json_line + '\n')
        
        print(f"  Saved {len(dataset)} examples to {output_file}")
    
    print(f"\nAll JSONL files saved in '{output_dir}' directory!")

if __name__ == "__main__":
    # Execute the main function when script is run directly
    dataset = main()
