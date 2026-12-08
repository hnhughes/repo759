#include "reduce.cuh"
#include <cuda.h>

// implements the 'first add during global load' version (Kernel 4) for the
// parallel reduction g_idata is the array to be reduced, and is available on
// the device. g_odata is the array that the reduced results will be written to,
// and is available on the device. expects a 1D configuration. uses only
// dynamically allocated shared memory.
__global__ void reduce_kernel(float *g_idata, float *g_odata, unsigned int n){
    // perform first level of reduction upon reading from
    // global memory and writing to shared memory
    extern __shared__ float sdata[];

    unsigned int tid = threadIdx.x;
    unsigned int i = blockIdx.x*(blockDim.x*2) + threadIdx.x;
    // guard both loads since n need not be a multiple of 2*blockDim.x
    float sum = (i < n) ? g_idata[i] : 0.0f;
    if (i + blockDim.x < n) {
        sum += g_idata[i+blockDim.x];
    }
    sdata[tid] = sum;
    __syncthreads();

    // sequential addressing reduction in shared memory
    for (unsigned int s = blockDim.x/2; s > 0; s >>= 1) {
        if (tid < s) {
            sdata[tid] += sdata[tid + s];
        }
        __syncthreads();
    }

    // write result for this block to global memory
    if (tid == 0) {
        g_odata[blockIdx.x] = sdata[0];
    }
}

// the sum of all elements in the *input array should be written to the first
// element of the *input array. calls reduce_kernel repeatedly if needed. _No
// part_ of the sum should be computed on host. *input is an array of length N
// in device memory. *output is an array of length = (number of blocks needed
// for the first call of the reduce_kernel) in device memory. configures the
// kernel calls using threads_per_block threads per block. the function should
// end in a call to cudaDeviceSynchronize for timing purposes
__host__ void reduce(float **input, float **output, unsigned int N, unsigned int threads_per_block){
    unsigned int n = N;
    while (n > 1) {
        // each block reduces 2*threads_per_block elements
        unsigned int num_blocks = (n + 2*threads_per_block - 1) / (2*threads_per_block);
        reduce_kernel<<<num_blocks, threads_per_block, threads_per_block*sizeof(float)>>>(*input, *output, n);

        // the partial sums become the input of the next pass
        float *tmp = *input;
        *input = *output;
        *output = tmp;
        n = num_blocks;
    }
    cudaDeviceSynchronize();
}
