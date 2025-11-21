import React from 'react';
import { fetchProducts } from '../src/lib/api';

export default async function Page() {
  let products = [];
  try {
    products = await fetchProducts();
  } catch (e) {
    console.error(e);
  }

  return (
    <main className="min-h-screen bg-gray-50 p-8">
      <div className="max-w-4xl mx-auto">
        <h1 className="text-3xl font-bold mb-6">WolfKin — Products</h1>

        {products.length === 0 ? (
          <p className="text-gray-600">No products found. Try seeding one from the backend.</p>
        ) : (
          <ul className="grid grid-cols-1 sm:grid-cols-2 gap-6">
            {products.map(p => (
              <li key={p.id} className="bg-white rounded-lg shadow p-4">
                <div className="flex items-start gap-4">
                  <div className="w-20 h-20 bg-gray-100 rounded flex items-center justify-center text-gray-400">
                    img
                  </div>
                  <div>
                    <h2 className="font-semibold text-lg">{p.name}</h2>
                    <p className="text-sm text-gray-500">SKU: {p.sku}</p>
                    <p className="mt-2 text-gray-700">₹{(p.priceInPaise/100).toFixed(2)}</p>
                    <p className="text-sm mt-1 text-gray-600">Stock: {p.stock}</p>
                  </div>
                </div>
              </li>
            ))}
          </ul>
        )}
      </div>
    </main>
  );
}
