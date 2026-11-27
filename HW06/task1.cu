#include <cuda.h>
#include <iostream>
#include <random>
#include <cstdlib>
#include "matmul.cuh"

 int main(int argc, char *argv[]){
    if (argc != 3) {
        std::cerr << "Usage: " << argv[0] << " <n> <threads_per_block>\n";
        return 1;
    }

    //Reading the arguments
    size_t n = std::atoi(argv[1]);
    unsigned int threads_per_block = std::atoi(argv[2]);
    //Declaring arrays
    float* A = new float[n * n];
    float* B = new float[n * n];
    float* C = new float[n * n];
    float *devA, *devB, *devC;

    //Generating random numbers
    std::random_device rd;
    std::mt19937 gen(rd()); //call the random device with rd and store it in gen using mt19937 to generate the rand
    std::uniform_real_distribution<float> dist(-1.0f, 1.0f);

    //Fill the arrays
    for (size_t i=0; i< (n * n); i++){
        A[i] = dist(gen);
        B[i] = dist(gen);
    }

    //Declarations for time measurements
    cudaEvent_t startEvent, stopEvent;
    cudaEventCreate(&startEvent);
    cudaEventCreate(&stopEvent);

    //Allocate memory for A, B, and C
    cudaMalloc((void**)&devA, sizeof(float) * n * n);
    cudaMalloc((void**)&devB, sizeof(float) * n * n);
    cudaMemcpy(devA, A, n * n * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(devB, B, n * n * sizeof(float), cudaMemcpyHostToDevice);
    cudaMalloc((void**)&devC, sizeof(float) * n * n);

    cudaEventRecord(startEvent, 0);
    //Call matmul
    matmul(devA, devB, devC, n, threads_per_block);
    cudaEventRecord(stopEvent, 0);
    cudaEventSynchronize(stopEvent);
    float elapsedTime;
    cudaEventElapsedTime(&elapsedTime, startEvent, stopEvent);

    // Read C from the device
    cudaMemcpy(C, devC, sizeof(float) * n * n, cudaMemcpyDeviceToHost);

    //Printing out the last element of the resulting matrix
    std::cout << C[n * n - 1] << "\n";

    //Printing out the time taken to runt the matmul
    std::cout << elapsedTime << "\n";

    // Free global memory
    delete[] A;
    delete[] B;
    delete[] C;
    cudaFree(devA);
    cudaFree(devB);
    cudaFree(devC);
    cudaEventDestroy(startEvent);
    cudaEventDestroy(stopEvent);
    
    return 0;

}