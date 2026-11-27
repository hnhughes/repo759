#include <cuda.h>
#include <iostream>
#include <random>
#include <cstdlib>
#include "stencil.cuh"

 int main(int argc, char *argv[]){
    if (argc != 4) {
        std::cerr << "Usage: " << argv[0] << " <n> <R> <threads_per_block>\n";
        return 1;
    }

    //Reading arguments
    size_t n = std::atoi(argv[1]);
    size_t R = std::atoi(argv[2]);
    unsigned int threads_per_block = std::atoi(argv[3]);

    //Creating the mask, image, and output arrays
    float* mask = new float[2 * R + 1];
    float* image = new float[n];
    float* output = new float[n];
   
    //Generating random numbers
    std::random_device rd;
    std::mt19937 gen(rd()); //call the random device with rd and store it in gen using mt19937 to generate the rand
    std::uniform_real_distribution<float> dist_mask(-1.0f, 1.0f);
    std::uniform_real_distribution<float> dist_image(-1.0f, 1.0f);

    //Fill the arrays
    for (size_t i=0; i< (2 * R + 1); i++){
        mask[i] = dist_mask(gen);
    }
    for (size_t j=0; j< n; j++){
        image[j] = dist_image(gen);
    }

    //Declare the device arrays
    float *devMask, *devImage, *devOutput;

    //Declarations for time measurements
    cudaEvent_t startEvent, stopEvent;
    cudaEventCreate(&startEvent);
    cudaEventCreate(&stopEvent);

    //Allocate memory for A, B, and C
    cudaMalloc((void**)&devMask, sizeof(float) * (2 * R + 1));
    cudaMalloc((void**)&devImage, sizeof(float) * n);
    cudaMemcpy(devMask, mask, (2 * R + 1) * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(devImage, image, n * sizeof(float), cudaMemcpyHostToDevice);
    cudaMalloc((void**)&devOutput, sizeof(float) * n);

    cudaEventRecord(startEvent, 0);
    //Call stencil
    stencil(devImage, devMask, devOutput, n, R, threads_per_block);
    cudaEventRecord(stopEvent, 0);
    cudaEventSynchronize(stopEvent);
    float elapsedTime;
    cudaEventElapsedTime(&elapsedTime, startEvent, stopEvent);

    // Read Output from the device
    cudaMemcpy(output, devOutput, sizeof(float) * n, cudaMemcpyDeviceToHost);

    //Printing out the last element of the output
    std::cout << output[n - 1] << "\n";

    //Printing out the time taken to runt the stencil
    std::cout << elapsedTime << "\n";

    // Free global memory
    delete[] mask;
    delete[] image;
    delete[] output;
    cudaFree(devMask);
    cudaFree(devImage);
    cudaFree(devOutput);
    cudaEventDestroy(startEvent);
    cudaEventDestroy(stopEvent);
    
    return 0;

}