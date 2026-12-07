#include <cuda.h>
#include <iostream>
#include <random>
#include <cstdlib>
#include "matmul.cuh"

int main(int argc, char *argv[]){
    if (argc != 3) {
        std::cerr << "Usage: " << argv[0] << " <n> <block_dim>\n";
        return 1;
    }

    //Reading arguments
    size_t n = std::atoi(argv[1]);
    unsigned int block_dim = std::atoi(argv[2]);

    //Generating random numbers
    std::random_device rd;
    std::mt19937 gen(rd()); //call the random device with rd and store it in gen using mt19937 to generate the rand
    std::uniform_int_distribution<int> dist_int(-10, 10);
    std::uniform_real_distribution<float> dist_float(-1.0f, 1.0f);
    std::uniform_real_distribution<double> dist_double(-1.0, 1.0);

    //Declarations for time measurements
    cudaEvent_t startEvent, stopEvent;
    cudaEventCreate(&startEvent);
    cudaEventCreate(&stopEvent);
    float elapsedTime;

    // ---------------- matmul_1 (int) ----------------
    //Creating the A, B, and C arrays
    int* A1 = new int[n * n];
    int* B1 = new int[n * n];
    int* C1 = new int[n * n];

    //Fill the arrays
    for (size_t i=0; i< n * n; i++){
        A1[i] = dist_int(gen);
        B1[i] = dist_int(gen);
    }

    //Declare the device arrays
    int *devA1, *devB1, *devC1;

    //Allocate memory for A, B, and C
    cudaMalloc((void**)&devA1, sizeof(int) * n * n);
    cudaMalloc((void**)&devB1, sizeof(int) * n * n);
    cudaMalloc((void**)&devC1, sizeof(int) * n * n);
    cudaMemcpy(devA1, A1, n * n * sizeof(int), cudaMemcpyHostToDevice);
    cudaMemcpy(devB1, B1, n * n * sizeof(int), cudaMemcpyHostToDevice);

    cudaEventRecord(startEvent, 0);
    //Call matmul_1
    matmul_1(devA1, devB1, devC1, n, block_dim);
    cudaEventRecord(stopEvent, 0);
    cudaEventSynchronize(stopEvent);
    cudaEventElapsedTime(&elapsedTime, startEvent, stopEvent);

    // Read C from the device
    cudaMemcpy(C1, devC1, sizeof(int) * n * n, cudaMemcpyDeviceToHost);

    //Printing out the first and last element of C
    std::cout << C1[0] << "\n";
    std::cout << C1[n * n - 1] << "\n";

    //Printing out the time taken to run matmul_1
    std::cout << elapsedTime << "\n";

    // Free memory
    delete[] A1;
    delete[] B1;
    delete[] C1;
    cudaFree(devA1);
    cudaFree(devB1);
    cudaFree(devC1);

    // ---------------- matmul_2 (float) ----------------
    //Creating the A, B, and C arrays
    float* A2 = new float[n * n];
    float* B2 = new float[n * n];
    float* C2 = new float[n * n];

    //Fill the arrays
    for (size_t i=0; i< n * n; i++){
        A2[i] = dist_float(gen);
        B2[i] = dist_float(gen);
    }

    //Declare the device arrays
    float *devA2, *devB2, *devC2;

    //Allocate memory for A, B, and C
    cudaMalloc((void**)&devA2, sizeof(float) * n * n);
    cudaMalloc((void**)&devB2, sizeof(float) * n * n);
    cudaMalloc((void**)&devC2, sizeof(float) * n * n);
    cudaMemcpy(devA2, A2, n * n * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(devB2, B2, n * n * sizeof(float), cudaMemcpyHostToDevice);

    cudaEventRecord(startEvent, 0);
    //Call matmul_2
    matmul_2(devA2, devB2, devC2, n, block_dim);
    cudaEventRecord(stopEvent, 0);
    cudaEventSynchronize(stopEvent);
    cudaEventElapsedTime(&elapsedTime, startEvent, stopEvent);

    // Read C from the device
    cudaMemcpy(C2, devC2, sizeof(float) * n * n, cudaMemcpyDeviceToHost);

    //Printing out the first and last element of C
    std::cout << C2[0] << "\n";
    std::cout << C2[n * n - 1] << "\n";

    //Printing out the time taken to run matmul_2
    std::cout << elapsedTime << "\n";

    // Free memory
    delete[] A2;
    delete[] B2;
    delete[] C2;
    cudaFree(devA2);
    cudaFree(devB2);
    cudaFree(devC2);

    // ---------------- matmul_3 (double) ----------------
    //Creating the A, B, and C arrays
    double* A3 = new double[n * n];
    double* B3 = new double[n * n];
    double* C3 = new double[n * n];

    //Fill the arrays
    for (size_t i=0; i< n * n; i++){
        A3[i] = dist_double(gen);
        B3[i] = dist_double(gen);
    }

    //Declare the device arrays
    double *devA3, *devB3, *devC3;

    //Allocate memory for A, B, and C
    cudaMalloc((void**)&devA3, sizeof(double) * n * n);
    cudaMalloc((void**)&devB3, sizeof(double) * n * n);
    cudaMalloc((void**)&devC3, sizeof(double) * n * n);
    cudaMemcpy(devA3, A3, n * n * sizeof(double), cudaMemcpyHostToDevice);
    cudaMemcpy(devB3, B3, n * n * sizeof(double), cudaMemcpyHostToDevice);

    cudaEventRecord(startEvent, 0);
    //Call matmul_3
    matmul_3(devA3, devB3, devC3, n, block_dim);
    cudaEventRecord(stopEvent, 0);
    cudaEventSynchronize(stopEvent);
    cudaEventElapsedTime(&elapsedTime, startEvent, stopEvent);

    // Read C from the device
    cudaMemcpy(C3, devC3, sizeof(double) * n * n, cudaMemcpyDeviceToHost);

    //Printing out the first and last element of C
    std::cout << C3[0] << "\n";
    std::cout << C3[n * n - 1] << "\n";

    //Printing out the time taken to run matmul_3
    std::cout << elapsedTime << "\n";

    // Free memory
    delete[] A3;
    delete[] B3;
    delete[] C3;
    cudaFree(devA3);
    cudaFree(devB3);
    cudaFree(devC3);
    cudaEventDestroy(startEvent);
    cudaEventDestroy(stopEvent);

    return 0;

}
