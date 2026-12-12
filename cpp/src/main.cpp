#include "mock/calculator.hpp"

#include <iostream>

int main()
{
    std::cout << "2 + 3 = " << mock::add(2, 3) << '\n';
    return 0;
}
