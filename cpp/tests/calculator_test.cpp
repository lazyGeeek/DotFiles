#include "mock/calculator.hpp"

#include <gtest/gtest.h>

#include <optional>

TEST(CalculatorTest, AddsNumbers)
{
    EXPECT_EQ(mock::add(2, 3), 5);
    EXPECT_EQ(mock::add(-2, 2), 0);
}

TEST(CalculatorTest, DividesNumbers)
{
    EXPECT_EQ(mock::divide(10.0, 4.0), 2.5);
}

TEST(CalculatorTest, DivisionByZeroReturnsNothing)
{
    EXPECT_EQ(mock::divide(1.0, 0.0), std::nullopt);
}
