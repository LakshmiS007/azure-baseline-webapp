const app = require('./app');

// App Service tells the app which port to use via the PORT variable
const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`Server listening on port ${PORT}`);
});
