import React, { Component } from "react";
import "./DatabaseDemo.css";

class DatabaseDemo extends Component {
  constructor(props) {
    super(props);

    this.state = {
      transactions: [],
      text_amt: "",
      text_desc: "",
      loading: false,
      error: "",
      success: ""
    };
  }

  componentDidMount() {
    this.populateData();
  }

  async apiRequest(url, options = {}) {
    const response = await fetch(url, {
      ...options,
      credentials: "same-origin"
    });

    if (response.redirected || response.status === 401) {
      throw new Error(
        "Your session may have expired. Please refresh the page."
      );
    }

    const contentType =
      response.headers.get("content-type") || "";

    if (!contentType.includes("application/json")) {
      throw new Error("Unexpected response from the server");
    }

    const data = await response.json();

    if (!response.ok) {
      throw new Error(
        data.message || `Request failed: ${response.status}`
      );
    }

    return data;
  }

  async populateData() {
    this.setState({
      loading: true,
      error: ""
    });

    try {
      const data = await this.apiRequest("/api/transaction");

      this.setState({
        transactions: Array.isArray(data.result)
          ? data.result
          : []
      });
    } catch (error) {
      this.setState({
        error: error.message
      });
    } finally {
      this.setState({
        loading: false
      });
    }
  }

  handleTextChange = (event) => {
    this.setState({
      [event.target.name]: event.target.value
    });
  };

  handleButtonClick = async () => {
    if (this.state.loading) return;

    const amount = Number(this.state.text_amt);
    const description = this.state.text_desc.trim();

    if (
      !Number.isFinite(amount) ||
      amount <= 0 ||
      !description ||
      description.length > 255
    ) {
      this.setState({
        error: "Enter a positive amount and a valid description.",
        success: ""
      });

      return;
    }

    this.setState({
      loading: true,
      error: "",
      success: ""
    });

    try {
      await this.apiRequest("/api/transaction", {
        method: "POST",
        headers: {
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          amount,
          desc: description
        })
      });

      this.setState({
        text_amt: "",
        text_desc: "",
        success: "Transaction added successfully."
      });

      await this.populateData();
    } catch (error) {
      this.setState({
        error: error.message
      });
    } finally {
      this.setState({
        loading: false
      });
    }
  };

  handleButtonClickDel = async (id) => {
    if (this.state.loading) return;

    const confirmed = window.confirm(
      `Are you sure you want to delete transaction ${id}?`
    );

    if (!confirmed) return;

    this.setState({
      loading: true,
      error: "",
      success: ""
    });

    try {
      await this.apiRequest(`/api/transaction/${id}`, {
        method: "DELETE"
      });

      this.setState({
        success: "Transaction deleted successfully."
      });

      await this.populateData();
    } catch (error) {
      this.setState({
        error: error.message
      });
    } finally {
      this.setState({
        loading: false
      });
    }
  };

  renderTableData() {
    return this.state.transactions.map((transaction) => {
      const { id, amount, description } = transaction;

      return (
        <tr key={id}>
          <td>{id}</td>
          <td>{amount}</td>
          <td>{description}</td>
          <td>
            <button
              type="button"
              disabled={this.state.loading}
              onClick={() => this.handleButtonClickDel(id)}
            >
              Delete
            </button>
          </td>
        </tr>
      );
    });
  }

  render() {
    const { loading, error, success } = this.state;

    return (
      <div>
        <h1 id="title">Aurora Database Demo Page</h1>

        {error && (
          <p role="alert" style={{ color: "#dc2626" }}>
            {error}
          </p>
        )}

        {success && (
          <p role="status" style={{ color: "#16a34a" }}>
            {success}
          </p>
        )}

        {loading && <p role="status">Processing request...</p>}

        <table id="transactions">
          <thead>
            <tr>
              <th>ID</th>
              <th>AMOUNT</th>
              <th>DESCRIPTION</th>
              <th>ACTION</th>
            </tr>
          </thead>

          <tbody>
            <tr>
              <td>New</td>

              <td>
                <input
                  type="number"
                  name="text_amt"
                  aria-label="Transaction amount"
                  min="0.01"
                  step="0.01"
                  value={this.state.text_amt}
                  onChange={this.handleTextChange}
                  disabled={loading}
                />
              </td>

              <td>
                <input
                  type="text"
                  name="text_desc"
                  aria-label="Transaction description"
                  maxLength={255}
                  value={this.state.text_desc}
                  onChange={this.handleTextChange}
                  disabled={loading}
                />
              </td>

              <td>
                <button
                  type="button"
                  onClick={this.handleButtonClick}
                  disabled={loading}
                >
                  Add
                </button>
              </td>
            </tr>

            {this.renderTableData()}
          </tbody>
        </table>
      </div>
    );
  }
}

export default DatabaseDemo;