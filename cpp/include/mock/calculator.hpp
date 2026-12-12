#pragma once

#include <optional>

namespace mock
{
    [[nodiscard]] int add(int lhs, int rhs);

    // Returns std::nullopt when the divisor is zero.
    [[nodiscard]] std::optional<double> divide(double dividend, double divisor);
} // namespace mock
