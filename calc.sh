#!/bin/bash
# ==============================================================================
# Arithmetic Expression Calculator (Infix -> Postfix -> Result)
# Fully conforms to Dijkstra's Shunting-Yard and Stack-based evaluation.
# Supports: + - * / ( ) and negative numbers/decimals with floating point.
# ==============================================================================

# ANSI Color Codes
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
RESET='\033[0m'

# --- Module 1: Stack Operations ---
stack=()

stack_push() {
    stack+=("$1")
}

stack_pop() {
    if [[ ${#stack[@]} -eq 0 ]]; then
        echo -e "${RED}ERROR: Stack underflow${RESET}" >&2
        exit 1
    fi
    POPPED="${stack[-1]}"
    unset 'stack[-1]'
}

stack_peek() {
    if [[ ${#stack[@]} -eq 0 ]]; then
        PEEKED=""
        return
    fi
    PEEKED="${stack[-1]}"
}

stack_empty() {
    [[ ${#stack[@]} -eq 0 ]]
}

# --- Module 2: Operator Precedence & Classification ---
precedence() {
    case "$1" in
        '+'|'-') echo 1 ;;
        '*'|'/') echo 2 ;;
        *) echo 0 ;;
    esac
}

is_operator() {
    [[ "$1" == '+' || "$1" == '-' || "$1" == '*' || "$1" == '/' ]]
}

# --- Module 3: Tokenizer ---
tokenise() {
    local expr="$1"
    tokens=()
    local i=0 len=${#expr} ch num prev_token
    while (( i < len )); do
        ch="${expr:$i:1}"
        
        # Skip whitespace
        if [[ "$ch" == ' ' || "$ch" == $'\t' ]]; then
            (( i++ ))
            continue
        fi
        
        # Number (digit or dot)
        if [[ "$ch" =~ [0-9\.] ]]; then
            num=""
            while (( i < len )) && [[ "${expr:$i:1}" =~ [0-9\.] ]]; do
                num+="${expr:$i:1}"
                (( i++ ))
            done
            tokens+=("$num")
            continue
        fi
        
        # Unary minus detection
        if [[ "$ch" == '-' ]]; then
            local tlen=${#tokens[@]}
            prev_token=""
            [[ $tlen -gt 0 ]] && prev_token="${tokens[$((tlen-1))]}"
            if [[ ${#tokens[@]} -eq 0 ]] || is_operator "$prev_token" || [[ "$prev_token" == '(' ]]; then
                (( i++ ))
                num="-"
                while (( i < len )) && [[ "${expr:$i:1}" =~ [0-9\.] ]]; do
                    num+="${expr:$i:1}"
                    (( i++ ))
                done
                tokens+=("$num")
                continue
            fi
        fi
        
        # Operator or parenthesis
        if is_operator "$ch" || [[ "$ch" == '(' || "$ch" == ')' ]]; then
            tokens+=("$ch")
            (( i++ ))
            continue
        fi
        
        echo -e "${RED}ERROR: Unknown character '$ch'${RESET}" >&2
        exit 1
    done
}

# --- Module 4: Infix to Postfix (Shunting-Yard) with Tracing ---
infix_to_postfix() {
    local token op p1 p2
    postfix=()
    stack=()
    
    # Trace arrays for visualization
    sy_tokens=()
    sy_stacks=()
    sy_queues=()
    
    for token in "${tokens[@]}"; do
        if [[ "$token" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]; then
            postfix+=("$token")
        elif [[ "$token" == '(' ]]; then
            stack_push "$token"
        elif [[ "$token" == ')' ]]; then
            while true; do
                if stack_empty; then
                    echo -e "${RED}ERROR: Mismatched parentheses${RESET}" >&2
                    exit 1
                fi
                stack_peek
                [[ "$PEEKED" == '(' ]] && break
                stack_pop
                postfix+=("$POPPED")
            done
            stack_pop # discard '('
        elif is_operator "$token"; then
            p1=$(precedence "$token")
            while true; do
                stack_peek
                [[ -z "$PEEKED" || "$PEEKED" == '(' ]] && break
                p2=$(precedence "$PEEKED")
                if (( p2 >= p1 )); then
                    stack_pop
                    postfix+=("$POPPED")
                else
                    break
                fi
            done
            stack_push "$token"
        fi
        
        # Record trace state
        sy_tokens+=("$token")
        sy_stacks+=("${stack[*]}")
        sy_queues+=("${postfix[*]}")
    done
    
    while ! stack_empty; do
        stack_peek
        if [[ "$PEEKED" == '(' || "$PEEKED" == ')' ]]; then
            echo -e "${RED}ERROR: Mismatched parentheses${RESET}" >&2
            exit 1
        fi
        stack_pop
        postfix+=("$POPPED")
        
        # Record final drain steps
        sy_tokens+=("(drain)")
        sy_stacks+=("${stack[*]}")
        sy_queues+=("${postfix[*]}")
    done
}

# --- Module 5: Postfix Evaluation with Tracing ---
evaluate_postfix() {
    local token a b res action
    stack=()
    
    eval_tokens=()
    eval_actions=()
    eval_stacks=()
    
    for token in "${postfix[@]}"; do
        if [[ "$token" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]; then
            stack_push "$token"
            action="push $token"
        elif is_operator "$token"; then
            stack_pop; b="$POPPED"
            stack_pop; a="$POPPED"
            if [[ "$token" == '/' ]]; then
                # Handle division by zero check via bc or bash
                is_zero=$(echo "$b == 0" | bc 2>/dev/null)
                if [[ "$is_zero" -eq 1 ]]; then
                    echo -e "${RED}ERROR: Division by zero${RESET}" >&2
                    exit 1
                fi
            fi
            
            res=$(echo "scale=10; $a $token $b" | bc 2>/dev/null)
            # Remove trailing zeros and dot if integer
            res_clean=$(echo "$res" | sed -E 's/\.[0-9]*[1-9]/&/g; s/\.[0-9]*//g' 2>/dev/null)
            if [[ -n "$res_clean" ]]; then
                res="$res_clean"
            fi
            
            stack_push "$res"
            action="$a $token $b = $res"
        fi
        
        # Record eval trace
        eval_tokens+=("$token")
        eval_actions+=("$action")
        eval_stacks+=("${stack[*]}")
    done
    
    stack_pop
    RESULT="$POPPED"
    # Format the final result nicely (remove unnecessary decimals)
    RESULT_FORMATTED=$(echo "$RESULT" | sed -E 's/\.0+$//; s/(\.[0-9]*[1-9])0+$/\1/' 2>/dev/null)
    if [[ -n "$RESULT_FORMATTED" ]]; then
        RESULT="$RESULT_FORMATTED"
    fi
}

# --- Main Driver Script ---
interactive_mode=true
expression=""

# Check arguments
if [[ $# -gt 0 ]]; then
    interactive_mode=false
    expression="$*"
fi

# Print beautiful header
echo -e "${CYAN}┌──────────────────────────────────────────────────────────┐${RESET}"
echo -e "${CYAN}│             Arithmetic Expression Calculator             │${RESET}"
echo -e "${CYAN}│               Infix ➔ Postfix ➔ Evaluation               │${RESET}"
echo -e "${CYAN}└──────────────────────────────────────────────────────────┘${RESET}"

if $interactive_mode; then
    echo -n "Enter an infix expression (e.g., -9 + 25 * (10 / 2) - 100): "
    read -r expression
fi

if [[ -z "$expression" ]]; then
    echo -e "${RED}ERROR: Expression is empty.${RESET}"
    exit 1
fi

# 1. Tokenize
tokenise "$expression"

# 2. Convert to Postfix
infix_to_postfix

# 3. Evaluate
evaluate_postfix

# 4. Display Results and Traces
echo -e "\n${BOLD}Infix     :${RESET} $expression"
echo -n -e "${BOLD}Tokens    :${RESET} "
for t in "${tokens[@]}"; do
    echo -n " $t"
done
echo ""
echo -e "${BOLD}Postfix   :${RESET} ${postfix[*]}"
echo -e "────────────────────────────────────────────────────────────"
echo -e "${GREEN}${BOLD}Result    : $RESULT${RESET}"
echo -e "────────────────────────────────────────────────────────────"

# Display Shunting-Yard Trace
echo -e "\n${YELLOW}${BOLD}Shunting-Yard Trace:${RESET}"
printf "%-12s %-25s %-30s\n" "TOKEN" "STACK (bottom->top)" "OUTPUT (postfix so far)"
echo "────────────────────────────────────────────────────────────────────────────"
for i in "${!sy_tokens[@]}"; do
    printf "%-12s %-25s %-30s\n" "${sy_tokens[i]}" "${sy_stacks[i]}" "${sy_queues[i]}"
done

# Display Postfix Evaluation Trace
echo -e "\n${YELLOW}${BOLD}Postfix Evaluation Trace:${RESET}"
printf "%-12s %-25s %-30s\n" "TOKEN" "ACTION" "STACK (bottom->top)"
echo "────────────────────────────────────────────────────────────────────────────"
for i in "${!eval_tokens[@]}"; do
    printf "%-12s %-25s %-30s\n" "${eval_tokens[i]}" "${eval_actions[i]}" "${eval_stacks[i]}"
done
echo ""
