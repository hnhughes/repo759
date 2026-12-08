#include <cuda.h>
#include <iostream>
#include <random>
#include <cstdlib>
#include "reduce.cuh"

int main(int argc, char *argv[]){
    if (argc != 3) {
        std::cerr << "Usage: " << argv[0] << " <N> <threads_per_block>\n";
        return 1;
    }

    //Reading arguments
    unsigned int N = std::atoi(argv[1]);
    unsigned int threads_per_block = std::atoi(argv[2]);

    //Generating random numbers
    std::random_device rd;
    std::mt19937 gen(rd()); //call the random device with rd and store it in gen using mt19937 to generate the rand
    std::uniform_real_distribution<float> dist_float(-1.0f, 1.0f);

    //Declarations for time measurements
    cudaEvent_t startEvent, stopEvent;
    cudaEventCreate(&startEvent);
    cudaEventCreate(&stopEvent);
    float elapsedTime;

    //Creating the input array
    float* input = new float[N];

    //Fill the array
    for (unsigned int i=0; i< N; i++){
        input[i] = dist_float(gen);
    }

    //Number of blocks needed for the first call of reduce_kernel
    //(each block adds 2 * threads_per_block elements)
    unsigned int num_blocks = (N + 2 * threads_per_block - 1) / (2 * threads_per_block);

    //Declare the device arrays
    float *devInput, *devOutput;

    //Allocate memory for input and output
    cudaMalloc((void**)&devInput, sizeof(float) * N);
    cudaMalloc((void**)&devOutput, sizeof(float) * num_blocks);
    cudaMemcpy(devInput, input, N * sizeof(float), cudaMemcpyHostToDevice);

    cudaEventRecord(startEvent, 0);
    //Call reduce
    reduce(&devInput, &devOutput, N, threads_per_block);
    cudaEventRecord(stopEvent, 0);
    cudaEventSynchronize(stopEvent);
    cudaEventElapsedTime(&elapsedTime, startEvent, stopEvent);

    // Read the sum from the device (first element of the input array)
    float sum;
    cudaMemcpy(&sum, devInput, sizeof(float), cudaMemcpyDeviceToHost);

    //Printing out the resulting sum
    std::cout << sum << "\n";

    //Printing out the time taken to run reduce
    std::cout << elapsedTime << "\n";

    // Free memory
    delete[] input;
    cudaFree(devInput);
    cudaFree(devOutput);
    cudaEventDestroy(startEvent);
    cudaEventDestroy(stopEvent);

    return 0;

}
