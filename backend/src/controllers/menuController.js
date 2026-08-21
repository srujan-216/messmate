const Menu = require('../models/Menu');

// Get menu for specific date
exports.getMenu = async (req, res) => {
  try {
    const { date } = req.params;
    const menuDate = new Date(date);
    menuDate.setHours(0, 0, 0, 0);

    let menu = await Menu.findOne({
      date: {
        $gte: menuDate,
        $lt: new Date(menuDate.getTime() + 24 * 60 * 60 * 1000)
      }
    }).populate('createdBy', 'name email');

    if (!menu) {
      return res.json({
        success: true,
        message: 'No menu for this date',
        menu: {
          date: menuDate,
          meals: [
            { type: 'BREAKFAST', description: 'No menu set', available: false },
            { type: 'LUNCH', description: 'No menu set', available: false },
            { type: 'SNACKS', description: 'No menu set', available: false },
            { type: 'DINNER', description: 'No menu set', available: false }
          ]
        }
      });
    }

    res.json({ success: true, menu });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Save menu for date
exports.saveMenu = async (req, res) => {
  try {
    const { date, meals } = req.body;
    const userId = req.user.id;

    if (!date || !meals) {
      return res.status(400).json({ success: false, message: 'Missing date or meals' });
    }

    const menuDate = new Date(date);
    menuDate.setHours(0, 0, 0, 0);

    let menu = await Menu.findOne({
      date: {
        $gte: menuDate,
        $lt: new Date(menuDate.getTime() + 24 * 60 * 60 * 1000)
      }
    });

    if (menu) {
      menu.meals = meals;
      menu.createdBy = userId;
    } else {
      menu = new Menu({
        date: menuDate,
        meals,
        createdBy: userId
      });
    }

    await menu.save();
    res.json({ success: true, message: 'Menu saved', menu });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Reset menu to template
exports.resetMenu = async (req, res) => {
  try {
    const { date } = req.params;
    const menuDate = new Date(date);
    menuDate.setHours(0, 0, 0, 0);

    await Menu.deleteOne({
      date: {
        $gte: menuDate,
        $lt: new Date(menuDate.getTime() + 24 * 60 * 60 * 1000)
      }
    });

    res.json({ success: true, message: 'Menu reset to template' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Get template
exports.getTemplate = async (req, res) => {
  try {
    res.json({
      success: true,
      template: {
        BREAKFAST: { description: 'Breakfast items', available: true },
        LUNCH: { description: 'Lunch items', available: true },
        SNACKS: { description: 'Snacks', available: true },
        DINNER: { description: 'Dinner items', available: true }
      }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

// Update template
exports.updateTemplate = async (req, res) => {
  try {
    // Template is stored in config/template.json or similar
    // For now, just return success
    res.json({ success: true, message: 'Template updated' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
