from flask import Flask, jsonify, request
from database import reviews_collection # Mengambil koneksi dari database.py yang Anda punya

app = Flask(__name__)

# ==============================
#  ROUTES
# ==============================

# Welcome route
@app.route('/', methods=['GET'])
def home():
    return jsonify({"message": "Welcome to the Review Service (MongoDB Connected)"})

# Get all reviews
@app.route('/reviews', methods=['GET'])
def get_reviews():
    try:
        # Mengambil semua data dari MongoDB, hilangkan '_id' agar tidak error saat jsonify
        all_reviews = list(reviews_collection.find({}, {'_id': 0}))
        return jsonify(all_reviews)
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# Get reviews by product ID (PENTING untuk alur sistem Anda)
@app.route('/reviews/product/<int:product_id>', methods=['GET'])
def get_review_by_product_id(product_id):
    try:
        # Cari berdasarkan product_id di MongoDB
        filtered_reviews = list(reviews_collection.find({"product_id": product_id}, {'_id': 0}))
        return jsonify(filtered_reviews)
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# Create new review
@app.route('/reviews', methods=['POST'])
def create_review():
    data = request.get_json() or {}

    required_fields = ['product_id', 'review', 'rating']
    missing = [field for field in required_fields if field not in data]

    if missing:
        return jsonify({
            "error": f"Missing required fields: {', '.join(missing)}"
        }), 400

    try:
        # Siapkan data untuk MongoDB
        new_review = {
            'product_id': int(data['product_id']),
            'review': data['review'],
            'rating': int(data['rating']),
        }

        # Simpan ke MongoDB
        reviews_collection.insert_one(new_review)
        
        # Hilangkan '_id' bawaan Mongo sebelum dikirim sebagai response
        if '_id' in new_review:
            del new_review['_id']
            
        return jsonify(new_review), 201
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route('/reviews/product/<int:product_id>', methods=['DELETE'])
def delete_reviews_by_product(product_id):
    result = reviews_collection.delete_many({"product_id": product_id})
    return jsonify({"message": f"{result.deleted_count} reviews deleted"}), 200

# ==============================
#  RUN APP
# ==============================
if __name__ == '__main__':
    # Debug mode tetap True, pastikan host 0.0.0.0 agar bisa diakses dalam network Docker
    app.run(debug=True, host='0.0.0.0', port=5002)