// Includes almost all standard C++ libraries in one directive, which is convenient for competitive programming but increases compilation overhead.
#include <bits/stdc++.h> 
using namespace std;    // Avoids repeatedly writing the std:: prefix when accessing standard library components.

int main() {
    string name;
    int marks1, marks2, marks3;
    double average;
    
    cin >> name >> marks1 >> marks2 >> marks3;

    // Uses 3.0 to ensure floating-point division and preserve decimal values.
    average = (marks1 + marks2 + marks3)/3.0;

    // Displays the average with exactly two decimal places for consistent output formatting.
    cout << fixed << setprecision(2) << average << endl;
    return 0;
}