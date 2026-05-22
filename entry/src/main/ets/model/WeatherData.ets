export interface WeatherData {
  city: string;
  temp: string;
  condition: string;
  humidity: string;
  updatedAt: string;
}

export const DEFAULT_CITY: string = 'Istanbul';

export const CITY_WEATHER: Record<string, WeatherData> = {
  'Istanbul': {
    city: 'Istanbul',
    temp: '22°C',
    condition: 'Sunny',
    humidity: '55%',
    updatedAt: ''
  },
  'London': {
    city: 'London',
    temp: '14°C',
    condition: 'Cloudy',
    humidity: '72%',
    updatedAt: ''
  },
  'Tokyo': {
    city: 'Tokyo',
    temp: '19°C',
    condition: 'Rainy',
    humidity: '80%',
    updatedAt: ''
  },
  'New York': {
    city: 'New York',
    temp: '25°C',
    condition: 'Windy',
    humidity: '48%',
    updatedAt: ''
  }
};

export function getWeatherData(city: string): WeatherData {
  const base: WeatherData = CITY_WEATHER[city] ?? CITY_WEATHER[DEFAULT_CITY];
  const now = new Date();
  const hh = now.getHours().toString().padStart(2, '0');
  const mm = now.getMinutes().toString().padStart(2, '0');
  const result: WeatherData = {
    city: base.city,
    temp: base.temp,
    condition: base.condition,
    humidity: base.humidity,
    updatedAt: `${hh}:${mm}`
  };
  return result;
}

export function weatherToRecord(data: WeatherData): Record<string, Object> {
  const record: Record<string, Object> = {
    'city': data.city,
    'temp': data.temp,
    'condition': data.condition,
    'humidity': data.humidity,
    'updatedAt': data.updatedAt
  };
  return record;
}
