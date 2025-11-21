import { useState } from 'react';
import './App.css';
import { API_ENDPOINTS } from './config';

function App() {
  const [name, setName] = useState('');
  const [welcomeMessage, setWelcomeMessage] = useState('');

  const handleSubmit = async () => {
    if (!name.trim()) return;

    try {
      const response = await fetch(API_ENDPOINTS.greet, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ name }),
      });

      const data = await response.json();
      setWelcomeMessage(data.message);
    } catch (error) {
      console.error('Error:', error);
      setWelcomeMessage('Error connecting to server');
    }
  };

  return (
    <div className="app">
      <div className="container">
        <input
          type="text"
          placeholder="Enter name"
          value={name}
          onChange={(e) => setName(e.target.value)}
          onKeyPress={(e) => e.key === 'Enter' && handleSubmit()}
        />
        <button onClick={handleSubmit}>Submit</button>
        
        {welcomeMessage && (
          <div className="welcome-message">
            {welcomeMessage}
          </div>
        )}
      </div>
    </div>
  );
}

export default App;
