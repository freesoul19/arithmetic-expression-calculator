# Arithmetic Expression Calculator (Bash)

A fully functional infix-to-postfix parser and expression evaluator written in pure GNU Bash. 

This project implements Dijkstra's Shunting-Yard algorithm for parsing expressions, along with a stack-based evaluator that integrates with the Unix `bc` utility to compute results with high floating-point precision.

## 🚀 Features
- **Infix to Postfix Conversion:** Implements the Shunting-Yard algorithm using an array-simulated stack.
- **Unary Minus Handling:** Differentiates between subtraction (`-`) and negative values (e.g., `-9`).
- **Precision Arithmetic:** Pipes operands to `bc` for floating-point accuracy.
- **Error Checking:** Validates bracket balances, invalid characters, and intercepts division by zero.
- **Colorized Execution Traces:** Generates trace tables for stack and queue transitions.

---

## 📂 Repository Structure
- `calc.sh`: The core executable shell script.
- `PROJECT_SUMMARY.md`: Condensed academic summary report (submission format).
- `VIVA_PREP_GUIDE.md`: Study guide containing core concepts and interview Q&As.

---

## 💻 Quick Start

### Prerequisites
Ensure you have `bc` installed on your system. If not, install it using:
```bash
# Debian / Ubuntu
sudo apt-get install bc

# CentOS / RHEL
sudo yum install bc
```

### Installation & Run
1. Clone the repository and navigate inside:
   ```bash
   git clone https://github.com/freesoul19/arithmetic-expression-calculator.git
   cd arithmetic-expression-calculator
   ```
2. Grant execution permissions:
   ```bash
   chmod +x calc.sh
   ```
3. Run the script interactively:
   ```bash
   ./calc.sh
   ```
4. Alternatively, pass an expression directly as command-line arguments:
   ```bash
   ./calc.sh "-9 + 25 * (10 / 2) - 100"
   ```

---

## 📊 Sample Output
Running: `./calc.sh "-9 + 25 * (10 / 2) - 100"`

```text
┌──────────────────────────────────────────────────────────┐
│             Arithmetic Expression Calculator             │
│               Infix ➔ Postfix ➔ Evaluation               │
└──────────────────────────────────────────────────────────┘

Infix     : -9 + 25 * (10 / 2) - 100
Tokens    :  -9 + 25 * ( 10 / 2 ) - 100
Postfix   : -9 25 10 2 / * + 100 -
────────────────────────────────────────────────────────────
Result    : 16
────────────────────────────────────────────────────────────

Shunting-Yard Trace:
TOKEN        STACK (bottom->top)       OUTPUT (postfix so far)       
────────────────────────────────────────────────────────────────────────────
-9                                     -9                            
+            +                         -9                            
25           +                         -9 25                         
*            + *                       -9 25                         
(            + * (                     -9 25                         
10           + * (                     -9 25 10                      
/            + * ( /                   -9 25 10                      
2            + * ( /                   -9 25 10 2                    
)            + *                       -9 25 10 2 /                  
-            -                         -9 25 10 2 / * +              
100          -                         -9 25 10 2 / * + 100          
(drain)                                -9 25 10 2 / * + 100 -        

Postfix Evaluation Trace:
TOKEN        ACTION                    STACK (bottom->top)           
────────────────────────────────────────────────────────────────────────────
-9           push -9                   -9                            
25           push 25                   -9 25                         
10           push 10                   -9 25 10                      
2            push 2                    -9 25 10 2                    
/            10 / 2 = 5                -9 25 5                       
*            25 * 5 = 125              -9 125                        
+            -9 + 125 = 116            116                           
100          push 100                  116 100                       
-            116 - 100 = 16            16                            
```
