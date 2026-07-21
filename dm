{% extends 'base.html' %}

{% block content %}

<h2 class  = "mb-4 text-center">

Our Products

</h2>

<div class ="row"

{% for product in products %}

<div class="col-md-4 mb-4"> 

<div class="card shadow h-100">

<img src ="{{ product.image }}"
class="card-img-top">

<div class = "card-body">

<h4> {{ product.name }} </h4>

<p> {{ product.description }}</p>

<h5 class = "text-success">

${{ product.price }}

</h5>


</div>





from flask import Flask, render_template, redirect, url_for, session, flash, request

from products import products

app = Flask(__name__)
app.secret_key = "secret123"

def get_product(product_id):
    for product in products:
        if product["id"]  == product_id:
            return product
        return None
    

@app.route("/")
def home():
    return render_template("home.html")

@app.route("/products")
def product_list():
    return render_template("products.html", products=products)

@app.route("/add/add<int:id>")
def add_to_cart(id):

    cart = session.get("cart", {})

    item = str(id)

    if item in cart:
        cart[item] += 1

    else:
        cart[item] = 1

    session ["cart"] = cart

    flash("Product added successfully!", "success")

    return redirect(url_for("product_list"))

@app.route("/cart")
def cart():
    
    cart = session.get("cart", {})

    cart_items  = []

    grand_total  = 0

    for pid, qty in cart.items():

        product  = get_product(int(pid))

        total = product["price"] * qty

        grand_total += total

        cart_items.append({
            "product": product,
            "qty": qty,
            "total": total
        })

    return render_template(
        "cart.html",
        cart_items=cart_items,
        grand_total=grand_total
    )

@app.route("/update/<int:id>/<action>")
def update(id, action):

    cart = session.get("cart", {})

    item = str(id)

    if item in cart:

        if action == "increase":
            cart[item] += 1
        
        elif action  == "decrease":

            cart[item] -= 1

            if cart[item] <= 0:
                del cart[item]
    session["cart"] = cart

    return redirect(url_for("cart"))

@app.route("/remove/<int:id>")
def remove(id):
    
    cart  = session.get("cart", {})

    item = str(id)

    if item in cart:
        del cart[item]
    
    session["cart"] = cart

    flash("Item removed.", "warning")

    return redirect(url_for("cart"))

    cart  = session.get("cart", {})
@app.route("/checkout", methods=["GET", "POST"])
def checkout():

    if request.method == "POST":

        session.pop("cart", None)

        flash("Order placed successfully!", "success")

        return redirect(url_for("home"))
    
    cart = session.get("cart", {})
    grand_total  = 0

    items  = []

    for pid, qty in cart.items():

        product  = get_product(int(pid))

        total = product["price"] * qty

        grand_total += total

        items.append({
            "product": product,
            "qty": qty,
            "total": total
        })

    return render_template(
      "checkout.html",
      items=items,
      grand_total=grand_total
    )
    

if __name__ == "__main__":
    app.run(debug=True)

  
