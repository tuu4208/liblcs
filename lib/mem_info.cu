#include <sstream>
#include "lcs.h"

std::string FORMAT_SIZE(uint64_t size)
{
    std::ostringstream os;
    os.precision(2);
    os << std::fixed;

    if (size <= 1024)
    {
        os << size << " bytes";
    }
    else if (size <= 1024 * 1024)
    {
        os << size / 1024.0 << " KiB";
    }
    else if (size <= 1024 * 1024 * 1024)
    {
        os << size / 1024.0 / 1024.0 << " MiB";
    }
    else
    {
        os << size / 1024.0 / 1024.0 / 1024.0 << " GiB";
    }

    return os.str();
}

std::string CUDA_ERROR(cudaError_t cudaStatus)
{
	std::string ret;
	ret += "CUDA ";
	ret += cudaGetErrorString(cudaStatus);
	ret += ".";
	return ret;
}

int cuda_get_device_count()
{
	int ret = -1;
	cudaError_t cudaStatus = cudaGetDeviceCount(&ret);
	if(cudaStatus != cudaSuccess)
	{
		std::runtime_error(CUDA_ERROR(cudaStatus));
	}

	return ret;
}

uint64_t cuda_get_mem_free()
{
	uint64_t ret = 0, tmp = 0;
	cudaError_t cudaStatus = cudaMemGetInfo(&ret, &tmp);
	if(cudaStatus != cudaSuccess)
	{
		std::runtime_error(CUDA_ERROR(cudaStatus));
	}

	return ret;
}

uint64_t cuda_get_mem_total()
{
	uint64_t ret = 0, tmp = 0;
	cudaError_t cudaStatus = cudaMemGetInfo(&tmp, &ret);
	if(cudaStatus != cudaSuccess)
	{
		std::runtime_error(CUDA_ERROR(cudaStatus));
	}

	return ret;
}

uint64_t cuda_get_mem_allocated()
{
	return cuda_get_mem_total() - cuda_get_mem_free();
}


std::string cuda_get_alloc_error(cudaError_t cudaStatus, uint64_t size)
{
	std::string ret;
	ret += CUDA_ERROR(cudaStatus);
	
	if(cudaStatus == cudaErrorMemoryAllocation)
	{
		ret += " Tried to allocate " + FORMAT_SIZE(size) + " (";
		ret += FORMAT_SIZE(cuda_get_mem_total()) + " total capacity; ";
		ret += FORMAT_SIZE(cuda_get_mem_allocated()) + " already allocated; ";
		ret += FORMAT_SIZE(cuda_get_mem_free()) + " free)";
	}

	return ret;
}
