from src.mathops import add, multiply

def build_summary(x, y):
    total = add(x, y)
    product = multiply(x, y)
    return f"sum={total}; product={product}"

def render_metric(name, value):
    return f"{name}={value}"
