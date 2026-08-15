# Academic Project Report: Arithmetic Expression Calculator Using Unix Shell Script

**Course Title:** Operating System Lab  
**Course Code:** PCC-CSBS692  
**Academic Year:** 2025 - 2026  
**Department:** Computer Science and Business Systems  
**Institution:** Techno Main Salt Lake  

---

## 1. Abstract
This project presents the design and implementation of an Arithmetic Expression Calculator using Unix shell scripting (Bash). The application accepts arithmetic expressions from the user in infix notation and evaluates them while respecting operator precedence, parentheses, decimals, and negative numbers. The core implementation employs Dijkstra's Shunting-Yard algorithm to parse and convert the tokenized infix expression into Postfix notation (Reverse Polish Notation), followed by a stack-based evaluation pipeline using the `bc` utility for high-precision floating-point arithmetic. The application provides detailed step-by-step traces of stack and queue structures during conversion and evaluation stages. This project demonstrates the viability and efficiency of using shell scripting for algorithmic problem-solving within Unix-like environments.

---

## 2. Problem Definition and Objectives
### 2.1 Problem Statement
Evaluating arithmetic expressions in computer systems requires converting human-readable infix notation (where operators sit between operands, e.g., `A + B`) into a form that machines can evaluate linearly without backtracking. The objective is to build a shell script that reads a raw mathematical expression, parses it into valid tokens, converts it into postfix notation (where operators follow operands, e.g., `A B +`), and evaluates the result with floating-point accuracy.

### 2.2 Scope and Objectives
- **Precedence Handling:** Support addition (`+`), subtraction (`-`), multiplication (`*`), and division (`/`) operators, respecting standard mathematical precedence.
- **Parentheses Validation:** Override operator precedence using parentheses and validate matching pairs.
- **Floating-Point Precision:** Support operations on real numbers (decimals) with fractional components.
- **Unary Operator Handling:** Parse negative numbers (unary minus) correctly, separating them from subtraction operations.
- **Verbose Observability:** Print tracing tables detailing intermediate stack and queue states for both conversion and evaluation steps.

### 2.3 Exclusions and Assumptions
- Exponentiation (`^`) and modulo (`%`) operators are excluded from the initial scope.
- The input expression is assumed to consist of valid characters (digits, decimal points, operators, and parentheses).
- The system assumes a Unix/Linux environment with GNU Bash version 4.0 or higher and the `bc` (basic calculator) utility installed.

---

## 3. System Design and Architecture
### 3.1 Mermaid Flowchart
The following diagram describes the processing flow of the expression evaluator:

```mermaid
graph TD
    A([Start]) --> B[Read Infix Expression Input]
    B --> C[Tokenize Input String]
    C --> D{Verify Tokens}
    D -- Invalid Character --> E[Print Error & Exit]
    D -- Valid --> F[Convert Infix to Postfix Shunting-Yard]
    F --> G{Parentheses Match?}
    G -- No --> H[Print Mismatched Error & Exit]
    G -- Yes --> I[Evaluate Postfix Expression via Stack]
    I --> J{Division by Zero?}
    J -- Yes --> K[Print Arithmetic Error & Exit]
    J -- No --> L[Format and Print Final Result]
    L --> M[Print Conversion & Evaluation Trace Tables]
    M --> N([End])
```

### 3.2 System Modules and Data Structures
The script is structured into modular functional components, using Bash arrays as stacks:
- **Stack Structure:** Implemented using standard Bash arrays where `stack+=("value")` simulates a push operation and `unset 'stack[-1]'` simulates a pop operation.
- **Tokenizer Module:** Scans the input string character by character to group multi-digit values, decimal points, and unary negative symbols into distinct tokens.
- **Shunting-Yard Module:** Employs an operator stack and an output queue to reorder tokens according to operator precedence.
- **Evaluation Module:** Processes the postfix queue using a value stack and computes intermediate operations using `bc`.

---

## 4. Algorithmic Logic
### 4.1 Tokenization Algorithm
```
1. Initialize an empty tokens array, set index i = 0.
2. While i < length(expression):
   a. If character at index i is whitespace, skip and increment i.
   b. If character is digit or '.', consume all consecutive numeric/dot characters into a token.
   c. If character is '-' AND (tokens array is empty OR last token is an operator OR last token is '('):
      i. Treat as unary minus.
      ii. Consume following numeric/dot characters into a single negative number token.
   d. If character is an operator (+, -, *, /) or parenthesis:
      i. Append as a single-character token.
   e. Otherwise, report unknown character error and exit.
```

### 4.2 Shunting-Yard Algorithm (Infix to Postfix)
```
1. Initialize an empty output queue (postfix) and an empty operator stack.
2. For each token in the tokenized stream:
   a. If token is a number: add to output queue.
   b. If token is '(': push to operator stack.
   c. If token is ')':
      i. Pop operators from stack and add to output queue until '(' is peeked.
      ii. If stack becomes empty without finding '(', report mismatched parentheses error.
      iii. Pop '(' from stack and discard.
   d. If token is an operator O1:
      i. While top of operator stack is an operator O2 with precedence >= O1:
         - Pop O2 from stack and add to output queue.
      ii. Push O1 to operator stack.
3. While the operator stack is not empty:
   a. If a parenthesis is found on the stack, report mismatched parentheses error.
   b. Pop operator and add to output queue.
```

### 4.3 Postfix Evaluation Algorithm
```
1. Initialize an empty evaluation stack.
2. For each token in the postfix queue:
   a. If token is a number: push to evaluation stack.
   b. If token is an operator:
      i. Pop value B, then pop value A.
      ii. If operator is '/' and B == 0, report division by zero error.
      iii. Compute result = A operator B using bc utility.
      iv. Push result back onto evaluation stack.
3. Pop the final remaining value from the stack as the final result.
```

---

## 5. Implementation Summary
The program is implemented as a shell script named `calc.sh`.
- **Target OS:** Ubuntu 22.04 LTS (or any Unix-like OS with Bash shell)
- **Interpreter:** `/bin/bash`
- **Dependencies:** `bc` (for arbitrary-precision math), `sed` (for output sanitization)
- **Execution Commands:**
  ```bash
  # Make the script executable
  chmod +x calc.sh
  
  # Run interactively
  ./calc.sh
  
  # Run directly with expression arguments
  ./calc.sh "-9 + 25 * (10 / 2) - 100"
  ```

---

## 6. Empirical Results and Trace Analysis
### 6.1 Sample Evaluation Run
For the test expression: `-9 + 25 * (10 / 2) - 100`

- **Infix:** `-9 + 25 * (10 / 2) - 100`
- **Tokens:** `-9` `+` `25` `*` `(` `10` `/` `2` `)` `-` `100`
- **Postfix:** `-9` `25` `10` `2` `/` `*` `+` `100` `-`
- **Result:** `16`

### 6.2 Shunting-Yard Trace Table
The state transitions of the operator stack and output queue during parsing are documented below:

| Token | Operator Stack (bottom->top) | Output Queue (postfix so far) |
|---|---|---|
| `-9` | *empty* | `-9` |
| `+` | `+` | `-9` |
| `25` | `+` | `-9 25` |
| `*` | `+ *` | `-9 25` |
| `(` | `+ * (` | `-9 25` |
| `10` | `+ * (` | `-9 25 10` |
| `/` | `+ * ( /` | `-9 25 10` |
| `2` | `+ * ( /` | `-9 25 10 2` |
| `)` | `+ *` | `-9 25 10 2 /` |
| `-` | `-` | `-9 25 10 2 / * +` |
| `100` | `-` | `-9 25 10 2 / * + 100` |
| *(drain)* | *empty* | `-9 25 10 2 / * + 100 -` |

### 6.3 Postfix Evaluation Trace Table
The stack operations and intermediate calculation results are documented below:

| Token | Action | Evaluation Stack (bottom->top) |
|---|---|---|
| `-9` | Push `-9` | `-9` |
| `25` | Push `25` | `-9 25` |
| `10` | Push `10` | `-9 25 10` |
| `2` | Push `2` | `-9 25 10 2` |
| `/` | `10 / 2 = 5` | `-9 25 5` |
| `*` | `25 * 5 = 125` | `-9 125` |
| `+` | `-9 + 125 = 116` | `116` |
| `100` | Push `100` | `116 100` |
| `-` | `116 - 100 = 16` | `16` |

---

## 7. Conclusion and Future Scope
### 7.1 Conclusion
The Arithmetic Expression Calculator was successfully implemented and evaluated. The Shunting-Yard algorithm proved highly effective in handling operator precedence and parenthetical hierarchies, while the stack-based evaluator coupled with the `bc` utility successfully handled floating-point operations. The colorized, detailed tracing tables serve as a valuable tool for learning the mechanics of parsing algorithms.

### 7.2 Future Scope
- **Exponentiation Support:** Implement right-associativity to support the `^` operator.
- **Built-in Functions:** Extend the tokenizer and evaluator to support mathematical functions such as `sqrt()`, `sin()`, and `cos()`.
- **REPL Interface:** Build a continuous Read-Eval-Print-Loop shell so users can input multiple expressions without restarting the script.

---

## 8. References
1. E. W. Dijkstra, "Algol 60 Translation: Shunting-Yard Algorithm," *Mathematisch Centrum*, Amsterdam, 1961.
2. D. E. Knuth, *The Art of Computer Programming, Volume 1: Fundamental Algorithms*, 3rd ed. Addison-Wesley, 1997.
3. A. V. Aho, M. S. Lam, R. Sethi, and J. D. Ullman, *Compilers: Principles, Techniques, and Tools*, 2nd ed. Pearson Education, 2006.
4. A. Robbins and N. H. F. Beebe, *Classic Shell Scripting*. O'Reilly Media, 2005.
