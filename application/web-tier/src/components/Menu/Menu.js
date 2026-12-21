import React from 'react';
import { bool } from 'prop-types';
import { StyledMenu } from './Menu.styled';
import { Link } from 'react-router-dom';

const Menu = ({ open, ...props }) => {
  const tabIndex = open ? 0 : -1;

  const menuItemStyle = {
    paddingBottom: "2em",
    float: "left"
  };

  return (
    <StyledMenu open={open} aria-hidden={!open} {...props}>
      <div>
        <nav>
          <ul>
            <li>
              <Link
                to="/"
                tabIndex={tabIndex}
                style={{ outline: "none", border: "none" }}
              >
                <div style={menuItemStyle}>
                  <span aria-hidden="true">🏠</span> Home
                </div>
              </Link>
            </li>

            <li>
              <Link
                to="/db"
                tabIndex={tabIndex}
                style={{ outline: "none", border: "none" }}
              >
                <div style={menuItemStyle}>
                  <span aria-hidden="true">📋</span> DB Demo
                </div>
              </Link>
            </li>

            <li>
              <a href="/logout" tabIndex={tabIndex}>
                <div style={menuItemStyle}>
                  <span aria-hidden="true">🔒</span> Logout
                </div>
              </a>
            </li>
          </ul>
        </nav>
      </div>
    </StyledMenu>
  );
};

Menu.propTypes = {
  open: bool.isRequired,
};

export default Menu;