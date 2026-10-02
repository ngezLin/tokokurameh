import api from './api';

export const getCurrentStore = async () => {
  const res = await api.get('/stores/current');
  return res.data;
};

export const getSubscriptionStatus = async () => {
  const res = await api.get('/subscription/status');
  return res.data;
};

export const updateCurrentStore = async (data) => {
  const res = await api.put('/stores/current', data);
  return res.data;
};
