import gzip
import os
import matplotlib.pyplot as plt
import sys

def merge_fastq_files(fastq_files, output_file):
    with gzip.open(output_file, 'wt') as outfile:
        for fastq_file in fastq_files:
            with gzip.open(fastq_file, 'rt') as infile:
                for line in infile:
                    outfile.write(line)

def count_read_lengths(fastq_file):
    read_lengths = []

    with gzip.open(fastq_file, 'rt') as file:
        while True:
            header = file.readline().strip()
            sequence = file.readline().strip()
            file.readline()  # Skip the separator line
            file.readline()  # Skip the quality line

            if not sequence:  # End of file
                break

            read_length = len(sequence)
            read_lengths.append(read_length)

    return read_lengths

def analyze_read_lengths(fastq_file):
    total_reads = 0
    reads_below_800bp = 0
    all_read_lengths = []

    read_lengths = count_read_lengths(fastq_file)
    total_reads += len(read_lengths)
    reads_below_800bp += sum(1 for length in read_lengths if length < 800)  # 800 bp threshold
    all_read_lengths.extend(read_lengths)  # Collect lengths

    return total_reads, reads_below_800bp, all_read_lengths

def main():
    fastq_directory = sys.argv[1]  # Get the FASTQ directory from command line
    fastq_files = sys.argv[2:]      # Get the FASTQ files from command line

    # Merge all FASTQ files into one
    merged_fastq_file = os.path.join(fastq_directory, 'merged.fastq.gz')
    merge_fastq_files(fastq_files, merged_fastq_file)

    # Analyze the read lengths from the merged file
    total_reads, reads_below_800bp, all_read_lengths = analyze_read_lengths(merged_fastq_file)

    # Print results to the console
    print(f'Total Reads: {total_reads}')
    print(f'Reads Below 800 bp: {reads_below_800bp}')
    print(f'Max Read Length: {max(all_read_lengths)}')
    print(f'Min Read Length: {min(all_read_lengths)}')

    # Save results to a text file
    results_file_path = os.path.join(fastq_directory, 'read_length_analysis.txt')
    with open(results_file_path, 'w') as results_file:
        results_file.write(f'Total Reads: {total_reads}\n')
        results_file.write(f'Reads Below 800 bp: {reads_below_800bp}\n')
        results_file.write(f'Max Read Length: {max(all_read_lengths)}\n')
        results_file.write(f'Min Read Length: {min(all_read_lengths)}\n')

    # Filter for reads below 1,000 bp
    reads_below_1kb = [length for length in all_read_lengths if length < 1000]

    # Calculate the total number of bases in reads below 1,000 bp
    total_bases_below_1kb = sum(reads_below_1kb)

    # Set up the figure
    plt.clf()  # Clear previous plots
    plt.hist(reads_below_1kb, bins=50, color='blue', alpha=0.7)  # Adjust bins as necessary
    plt.xlim(0, 1000)  # Set the x-axis limit to focus on 0-1,000 bp
    plt.title('Read Length Distribution for Reads Below 1,000 bp')
    plt.xlabel('Read Length (bp)')
    plt.ylabel('Frequency')
    plt.grid(axis='y', alpha=0.75)

    # Set specific ticks on the x-axis
    plt.xticks([200, 400, 600, 800, 1000])  # Set custom tick positions

    # Display the total number of bases in the plot
    plt.figtext(0.15, 0.85, f'Total Bases Below 1 kb: {total_bases_below_1kb}', fontsize=10)

    # Save the updated histogram as a PNG file in the same directory
    output_file_path = os.path.join(fastq_directory, 'read_length_distribution_below_1kb_with_ticks.png')
    plt.savefig(output_file_path, bbox_inches='tight')  # Save the figure
    plt.close()  # Close the plot to free up memory

if __name__ == "__main__":
    main()
