<?php
header('Content-Type: application/json');

// FILE STORAGE (Sebagai pengganti Database/Session agar data tidak hilang di Flutter)
$cartFile = '/tmp/cart_storage.json';

// Fungsi Helper untuk baca data dari file
function getCartData($file) {
    if (!file_exists($file)) return [];
    $content = file_get_contents($file);
    return json_decode($content, true) ?: [];
}

// Fungsi Helper untuk tulis data ke file
function saveCartData($file, $data) {
    file_put_contents($file, json_encode($data));
}

// URL Service dari Docker
$productServiceUrl = getenv('PRODUCT_SERVICE_URL') ?: "http://product-service:3000";
$reviewServiceUrl = getenv('REVIEW_SERVICE_URL') ?: "http://review-service:5002";

$action = $_GET['action'] ?? '';

function callService($url) {
    $ch = curl_init();
    curl_setopt($ch, CURLOPT_URL, $url);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_TIMEOUT, 5);
    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);
    return ($httpCode === 200) ? json_decode($response, true) : null;
}

switch ($action) {
    case 'add_to_cart':
        $productId = $_GET['product_id'] ?? '';
        $quantity = (int)($_GET['quantity'] ?? 1);

        $product = callService("$productServiceUrl/products/$productId");

        if (!$product) {
            echo json_encode(["error" => "Product invalid"]);
            break;
        }

        $pData = $product['data'] ?? $product;
        $cart = getCartData($cartFile);

        // Logika simpan ke file JSON
        if (isset($cart[$productId])) {
            $cart[$productId]['quantity'] += $quantity;
        } else {
            $cart[$productId] = [
                "product_id" => (int)$productId,
                "product_name" => $pData['name'],
                "price" => (int)$pData['price'],
                "quantity" => $quantity,
                "reviews" => []
            ];
        }

        saveCartData($cartFile, $cart);
        echo json_encode(["message" => "Successfully added to cart", "total_items" => count($cart)]);
        break;

    case 'view_cart':
        // Ambil dari file, bukan session
        echo json_encode(array_values(getCartData($cartFile)));
        break;

    case 'delete_from_cart':
        $productId = $_GET['product_id'] ?? '';
        $cart = getCartData($cartFile);
        if (isset($cart[$productId])) {
            unset($cart[$productId]);
            saveCartData($cartFile, $cart);
            echo json_encode(["message" => "Item removed from cart"]);
        } else {
            echo json_encode(["error" => "Item not found"]);
        }
        break;

    default:
        $cart = getCartData($cartFile);
        echo json_encode([
            "message" => "PHP Cart Service (File Storage Mode)",
            "active_items" => count($cart)
        ]);
        break;
}