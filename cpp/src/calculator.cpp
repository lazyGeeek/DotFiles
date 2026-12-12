#include "mock/calculator.hpp"

namespace mock
{
    int add(int lhs, int rhs)
    {
        return lhs + rhs;
    }

    std::optional<double> divide(double dividend, double divisor)
    {
        if (divisor == 0.0) {
            return std::nullopt;
        }
        return dividend / divisor;
    }
} // namespace mock
