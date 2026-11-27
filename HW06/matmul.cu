#include "matmul.cuh"
#include <cuda.h>

// Device multiplication function called by matMul()
// Compute C = A * B
__global__ void matmul_kernel(const float* A, const float* B, float* C, size_t n) {
    
    int bx = blockIdx.x;
    int tx = threadIdx.x;
    int dx = blockDim.x;
    int tId = bx * dx + tx;

    int row = tId / n;
    int col = tId % n;

    // Cvalue will end up storing the value of C[ty][tx].
    // That is, C.elements[ty * C. width + tx] = Cvalue
    float Cvalue = 0.;
    if (tId >= n * n) return;
    for (int i = 0; i < n; ++i) {
    float Avalue = A[row * n + i];
    float Bvalue = B[i * n + col];
    Cvalue += Avalue * Bvalue;
    }

    // Write matrix to device memory; each thread one element
    C[row * n + col] = Cvalue;
}

void matmul(const float* A, const float* B, float* C, size_t n, unsigned int threads_per_block){
    
    size_t size = n * n;
    unsigned int num_blocks = (size + threads_per_block -1) / threads_per_block;

    matmul_kernel<<<num_blocks, threads_per_block>>>(A, B, C, n);
    cudaDeviceSynchronize();

}