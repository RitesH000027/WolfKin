export async function fetchProducts() {
    try {
        const base = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8080/api';
        const url = `${base}/products`;
        const res = await fetch(url, {
            method: 'GET',
            headers: {
                'Content-Type': 'application/json',
            },
        });
        
        if (!res.ok) {
            throw new Error(`Failed to fetch products: ${res.status} ${res.statusText}`);
        }
        
        return await res.json();
    } catch (error) {
        console.error('Error fetching products:', error);
        throw error;
    }
}