from math import factorial

# factorial en lazos, en expresiones y anidado
n = 0
while n <= 10:
    print(factorial(n))
    n = n + 2
comb = factorial(6) // (factorial(2) * factorial(4))
print(comb)
es6 = factorial(3) == 6
print(es6)
print(factorial(factorial(3)))
print(factorial(20))
print(factorial(5) // factorial(3) - 1)
