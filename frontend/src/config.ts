// API configuration
const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || '/api';

export const API_ENDPOINTS = {
  greet: `${API_BASE_URL}/greet`,
};

export default API_BASE_URL;
