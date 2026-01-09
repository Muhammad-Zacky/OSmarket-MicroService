const express = require('express');
const cors = require('cors');
const { DataTypes } = require('sequelize');
const sequelize = require('./database');

const app = express();
app.use(cors());
app.use(express.json());

/* ===============================
   MODEL
================================ */
const Product = sequelize.define('Product', {
  name: {
    type: DataTypes.STRING,
    allowNull: false
  },
  price: {
    type: DataTypes.FLOAT,
    allowNull: false
  },
  description: {
    type: DataTypes.TEXT
  }
});

/* ===============================
   RESPONSE HELPER
================================ */
const success = (res, message, data = null) => {
  return res.status(200).json({
    success: true,
    message,
    data
  });
};

const error = (res, status, message) => {
  return res.status(status).json({
    success: false,
    message
  });
};

/* ===============================
   ROUTES
================================ */

// GET ALL PRODUCTS
app.get('/products', async (req, res) => {
  try {
    const products = await Product.findAll();
    success(res, 'Products retrieved successfully', products);
  } catch (err) {
    console.error('GET /products error:', err);
    error(res, 500, 'Failed to retrieve products');
  }
});

// GET PRODUCT BY ID
app.get('/products/:id', async (req, res) => {
  try {
    const product = await Product.findByPk(req.params.id);
    if (!product) return error(res, 404, 'Product not found');

    success(res, 'Product retrieved successfully', product);
  } catch (err) {
    console.error(err);
    error(res, 500, 'Failed to retrieve product');
  }
});

// CREATE PRODUCT
app.post('/products', async (req, res) => {
  try {
    const { name, price, description } = req.body;

    if (!name || !price)
      return error(res, 400, 'Name and price are required');

    const product = await Product.create({ name, price, description });
    success(res, 'Product created successfully', product);
  } catch (err) {
    console.error(err);
    error(res, 500, 'Failed to create product');
  }
});

// UPDATE PRODUCT
app.put('/products/:id', async (req, res) => {
  try {
    const product = await Product.findByPk(req.params.id);
    if (!product) return error(res, 404, 'Product not found');

    await product.update(req.body);
    success(res, 'Product updated successfully', product);
  } catch (err) {
    console.error(err);
    error(res, 500, 'Failed to update product');
  }
});

// DELETE PRODUCT
app.delete('/products/:id', async (req, res) => {
  try {
    const product = await Product.findByPk(req.params.id);
    if (!product) return error(res, 404, 'Product not found');

    await product.destroy();
    success(res, 'Product deleted successfully');
  } catch (err) {
    console.error(err);
    error(res, 500, 'Failed to delete product');
  }
});

/* ===============================
   START SERVER (PENTING)
================================ */
const PORT = process.env.PORT || 3000;

const startServer = async () => {
  try {
    await sequelize.authenticate();
    console.log('✅ Database connected');

    await sequelize.sync({ alter: true });
    console.log('✅ Database synced');

    app.listen(PORT, () => {
      console.log(`🚀 Product service running on port ${PORT}`);
    });
  } catch (err) {
    console.error('❌ Failed to start server:', err);
    process.exit(1);
  }
};

startServer();
